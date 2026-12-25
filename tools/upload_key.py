"""Rebuilds the same Google Play upload key from one secret phrase, on every build.

Why: GitHub keeps secrets write-only, and a keystore file is risky to store anywhere.
Instead the key is derived from the secret UPLOAD_KEY_SEED (set once in the repo's
Settings > Secrets and variables > Actions). The same phrase always gives the same key,
so every build signs with the same upload key. With Play App Signing, Google keeps the
real app signing key; this is only the upload key and can be reset from Play Console.

Usage (in CI):  UPLOAD_KEY_SEED=... python3 tools/upload_key.py <out_dir>
Writes <out_dir>/upload.p12 and <out_dir>/key.properties. Prints only the certificate's
SHA-256 fingerprint, never the phrase or the password.
"""
import hashlib, hmac, os, sys, datetime
from cryptography import x509
from cryptography.x509.oid import NameOID
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import rsa
from cryptography.hazmat.primitives.serialization import pkcs12


class Drbg:
    """HMAC-DRBG (SHA-256), deterministic from the seed."""
    def __init__(self, seed: bytes):
        self.k, self.v = b'\0' * 32, b'\1' * 32
        self._update(seed)

    def _update(self, data=b''):
        self.k = hmac.new(self.k, self.v + b'\0' + data, hashlib.sha256).digest()
        self.v = hmac.new(self.k, self.v, hashlib.sha256).digest()
        if data:
            self.k = hmac.new(self.k, self.v + b'\1' + data, hashlib.sha256).digest()
            self.v = hmac.new(self.k, self.v, hashlib.sha256).digest()

    def bytes(self, n):
        out = b''
        while len(out) < n:
            self.v = hmac.new(self.k, self.v, hashlib.sha256).digest()
            out += self.v
        self._update()
        return out[:n]


SMALL = [p for p in range(3, 2000) if all(p % d for d in range(2, int(p ** .5) + 1))]


def is_probable_prime(n, rng):
    if any(n % p == 0 for p in SMALL):
        return n in SMALL
    d, s = n - 1, 0
    while d % 2 == 0:
        d //= 2; s += 1
    for _ in range(40):
        a = 2 + int.from_bytes(rng.bytes(len(str(n))), 'big') % (n - 3)
        x = pow(a, d, n)
        if x in (1, n - 1):
            continue
        for _ in range(s - 1):
            x = pow(x, 2, n)
            if x == n - 1:
                break
        else:
            return False
    return True


def gen_prime(bits, rng, e=65537):
    while True:
        c = int.from_bytes(rng.bytes(bits // 8), 'big') | (3 << (bits - 2)) | 1
        if c % e != 1 and is_probable_prime(c, rng):
            return c


def build(seed: str, out_dir: str):
    s = seed.encode()
    # PBKDF2 first: slows down guessing of a short phrase (the key generation itself adds more).
    rng = Drbg(hashlib.pbkdf2_hmac('sha256', s, b'bilalapps-upload-key-v1', 600_000))
    e = 65537
    p = gen_prime(1536, rng); q = gen_prime(1536, rng)
    while q == p:
        q = gen_prime(1536, rng)
    if p < q:
        p, q = q, p
    n = p * q
    phi = (p - 1) * (q - 1)
    d = pow(e, -1, phi)
    key = rsa.RSAPrivateNumbers(p, q, d, d % (p - 1), d % (q - 1), pow(q, -1, p),
                                rsa.RSAPublicNumbers(e, n)).private_key()
    name = x509.Name([x509.NameAttribute(NameOID.COMMON_NAME, 'Bilal Apps'),
                      x509.NameAttribute(NameOID.ORGANIZATION_NAME, 'Bilal Apps')])
    cert = (x509.CertificateBuilder().subject_name(name).issuer_name(name).public_key(key.public_key())
            .serial_number(int.from_bytes(hashlib.sha256(b'serial' + s).digest()[:8], 'big'))
            .not_valid_before(datetime.datetime(2026, 1, 1))
            .not_valid_after(datetime.datetime(2076, 1, 1))
            .sign(key, hashes.SHA256()))
    password = hmac.new(s, b'bilalapps-upload-store-password', hashlib.sha256).hexdigest()
    p12 = pkcs12.serialize_key_and_certificates(b'upload', key, cert, None,
                                                serialization.BestAvailableEncryption(password.encode()))
    os.makedirs(out_dir, exist_ok=True)
    path = os.path.abspath(os.path.join(out_dir, 'upload.p12'))
    with open(path, 'wb') as f:
        f.write(p12)
    with open(os.path.join(out_dir, 'key.properties'), 'w') as f:
        f.write(f'storeFile={path}\nstorePassword={password}\nkeyAlias=upload\nkeyPassword={password}\nstoreType=PKCS12\n')
    fp = cert.fingerprint(hashes.SHA256()).hex(':').upper()
    print('Upload certificate SHA-256:', fp)


if __name__ == '__main__':
    seed = os.environ.get('UPLOAD_KEY_SEED', '')
    if len(seed) < 8:
        sys.exit('UPLOAD_KEY_SEED is missing or shorter than 8 characters')
    build(seed, sys.argv[1] if len(sys.argv) > 1 else '.')
