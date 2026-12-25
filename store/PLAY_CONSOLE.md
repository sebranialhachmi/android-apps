# Google Play Console: answers for every app

Generated from `store/listings/*.json` by `tools/play_sheet.py`. Developer name on all apps: **Bilal Apps**.

## Same for every app

- App or game: **App** · Free · Default language: **Arabic – ar**, translation: **English (United States) – en-US**
- Website: https://sebranialhachmi.github.io/ · Contact email: the developer email of the Play account (also add it to contact.txt in the site repo)
- Release file: `<app>.aab` from the latest GitHub release (needs the UPLOAD_KEY_SEED secret, otherwise it is debug-signed and Play refuses it). Use **Play App Signing** (Google-generated key).
- Contains ads: **Yes** (only after real AdMob IDs are in store/admob.json; until then the store build shows no ads → answer No)
- App access: **All functionality is available without special access** (accounts are optional).
- Content rating (IARC), category **All other app types** unless noted: violence No, sexuality No, profanity No, controlled substances No, gambling/simulated gambling No, user interaction/UGC sharing No, shares location with others No, digital purchases No, unrestricted web No → expected **Everyone / PEGI 3 / 3+**.
- Government app: No · News app: No · Health app: No · COVID: No · Data deletion for apps without accounts: not applicable
- Advertising ID declaration: **Yes, uses advertising ID** (AdMob) – purposes Advertising, Analytics, Fraud prevention.
- New personal developer accounts must run a **closed test with at least 12 testers for 14 days** before Production access.

## كنّاش: مصروفي وديوني · `com.bilalapps.kunnash`

- Store title (ar): **كنّاش: مصروفي وديوني** (20/30) · (en): **Kunnash: Spending & Debts** (25/30)
- Category: **Finance** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/kunnash.html · Account deletion URL: https://sebranialhachmi.github.io/delete-account.html
- Graphics: `store/assets/kunnash/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..05.jpg`
- Financial features declaration: Budgeting/personal finance tracker only (no transactions, no bank link)
- Permissions shown on Play: notifications
- Reviewer notes: —

**Short description (ar)** (70/80): سجّل مصروفك وديونك واشتراكاتك وحصالتك، مع تذكير الأقساط. بلا ربط بنكي.

**Short description (en)** (76/80): Track spending, debts, subscriptions and savings goals. No bank link needed.

<details><summary>Full description (ar / en)</summary>

كنّاش دفترك المالي في جيبك: تعرف كم معك، وأين ذهب مصروفك، ومن لك عنده ومن له عندك.

• المصاريف والدخل: سجّل أي مصروف بلمستين، واعرف رصيدك المتاح ومصروف الشهر، مع رسم يوضح أين ذهب مالك.
• الحصالة: اجمع لهدف (عمرة، سفر، جوال، طوارئ)، وشاهد النسبة وكم ينقصك، مع علامة عند تجاوز النصف واحتفال عند الاكتمال.
• الديون: سجّل ما لك وما عليك لكل شخص، وأرسل تذكيرًا مهذبًا عبر واتساب.
• اشتراكاتي: اعرف كم تدفع شهريًا وسنويًا، وموعد كل تجديد.
• أهداف بالأقساط: اشتريت هاتفًا بالتقسيط؟ يذكّرك كل شهر بالقسط ويريك المتبقي.
• المحفظة والمشتريات ومفكرتي وتقسيم الفاتورة مع الأصدقاء.
• راتبك يُضاف تلقائيًا كل شهر إن أردت.
• الوضع الليلي، والعربية والإنجليزية، وعملات الدول العربية.
• حساب اختياري بالإيميل لحفظ نسخة من بياناتك واسترجاعها على هاتف جديد، ويمكنك حذفه في أي وقت.

كنّاش لا يتصل بأي بنك ولا ينقل أي أموال، وبياناتك على هاتفك.

---

Kunnash is your money notebook: see how much you have, where it went, and who owes whom.

• Spending and income in two taps, with your available balance and a monthly chart.
• Piggy bank goals with progress, what's left, a 50% marker and a celebration when you finish.
• Debts per person, with a polite WhatsApp reminder.
• Subscriptions: monthly and yearly totals and renewal dates.
• Instalment goals: a monthly reminder and what's left to pay.
• Wallet, shopping list, notes and bill splitting.
• Dark mode, Arabic and English, Arab currencies.
• Optional email account to back up and restore your data, deletable anytime.

Kunnash never connects to a bank or moves money.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |
| Personal info → Email address | Collected, not shared (Supabase stores it for us) | Account management, App functionality | Optional |
| Financial info → Other financial info | Collected, not shared (backup copy on Supabase) | App functionality | Optional |

- Data encrypted in transit: **Yes**
- Users can request deletion: **Yes** (in app, and https://sebranialhachmi.github.io/delete-account.html)
- Processed only on device (not "collected"): photos

## حاسبة البلوت: قيد الصكة · `com.bilalapps.baloot`

- Store title (ar): **حاسبة البلوت: قيد الصكة** (23/30) · (en): **Baloot Score Calculator** (23/30)
- Category: **Tools** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/baloot.html
- Graphics: `store/assets/baloot/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..05.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: internet only
- Reviewer notes: Score keeper for the Baloot card game played offline with real cards. No gameplay, no betting, no prizes.

**Short description (ar)** (72/80): قيد البلوت لنا ولهم: صن وحكم والمشاريع والدبل والكبوت محسوبة لك حتى 152.

**Short description (en)** (79/80): Baloot scoring for two teams: Sun, Hokum, projects, doubles, Kaboot, up to 152.

<details><summary>Full description (ar / en)</summary>

حاسبة البلوت تقيّد الصكة بدل الورقة: سمِّ الفريقين، وأدخل كل جولة، ويجمع التطبيق النقاط حتى 152 ويعلن الفائز.

• نوع اللعب: صن أو حكم، واختيار الفريق المشتري.
• المضاعفة: عادي، دبل، ثري، فور (في الحكم)، وقهوة تنهي الصكة.
• الكبوت عند أخذ كل الأكلات.
• المشاريع لكل فريق: سرا، خمسين، مية، أربعمية، وبلوت، وتُحسب قيمتها حسب نوع اللعب.
• يحسب التطبيق نتيجة الجولة، بما فيها خسارة المشتري، ويعرضها قبل الحفظ.
• عند التعادل تختار الفريق الذي كسب الجولة.
• إدخال يدوي للنقاط إن أردت.
• جدول الجولات مع نوع كل جولة، وزر تراجع عن آخر جولة.
• إعلان الفائز، ثم صكة ثانية مع عدّ الصكات لكل فريق.
• الصكات السابقة محفوظة، ومشاركة النتيجة نصًا.
• الوضع الليلي.

الحساب مبني على القواعد السعودية الشائعة، وكل البيانات محفوظة على هاتفك بلا حساب.

---

Baloot Score Calculator keeps the score sheet for you: name the two teams, enter each hand, and the app adds the points up to 152 and announces the winner.

• Game type: Sun or Hokum, and the buying team.
• Doubling: normal, double, triple, four (Hokum) and Gahwa, which ends the game.
• Kaboot when one team takes every trick.
• Projects per team: Sira, Fifty, Hundred, Four Hundred and Baloot, valued by game type.
• The hand result is calculated for you, including a lost buy, and shown before saving.
• On a tie you choose who won the hand.
• Optional manual entry.
• Table of hands with their type, and undo for the last hand.
• Winner announcement, then a rematch with a game counter per team.
• Past games saved; share the score as text.
• Dark mode. The app interface is in Arabic.

Scoring follows common Saudi rules. All data stays on your phone, no account needed.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## صيانة السيارة: مواعيد وتذكير · `com.bilalapps.carcare`

- Store title (ar): **صيانة السيارة: مواعيد وتذكير** (28/30) · (en): **Car Care: Service Reminders** (27/30)
- Category: **Auto & Vehicles** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/car_care.html · Account deletion URL: https://sebranialhachmi.github.io/delete-account.html
- Graphics: `store/assets/car_care/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..04.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: notifications
- Reviewer notes: The email account is optional and only used to back up and restore the user's car data (Supabase). Users can delete the account and its server data from inside the app (account page). Notifications are used for maintenance reminders.

**Short description (ar)** (78/80): تابع الزيت والإطارات والفحص التقني والتأمين ورخصة السير، مع تذكير قبل كل موعد.

**Short description (en)** (72/80): Track oil, tyres, inspection, insurance and registration with reminders.

<details><summary>Full description (ar / en)</summary>

صيانة السيارة يذكّرك بكل ما تحتاجه سيارتك في وقته، ويحفظ سجل صيانتها.

• أضف سيارة أو أكثر مع قراءة العداد، وحدّثها بلمسة.
• بنود جاهزة: تغيير الزيت، الإطارات، الفحص التقني، رخصة السير، التأمين، البطارية، الفرامل، أو بند باسمك.
• لكل بند موعد بالتاريخ أو بالكيلومترات أو بالاثنين، ويتكرر كل عدد أشهر أو كيلومترات تختاره.
• ألوان واضحة: المتأخر بالأحمر، والقريب بالبرتقالي، والسليم بالأخضر، مع عدد الأيام والكيلومترات الباقية.
• تذكير قبل الموعد بيوم أو 3 أو 7 أو 14 أو 30 يومًا.
• اضغط "تم الآن" بعد الصيانة فيُحسب الموعد التالي تلقائيًا، ويُحفظ في السجل مع العداد والتكلفة.
• حساب اختياري بالإيميل لحفظ نسخة من سياراتك وسجلها واسترجاعها على هاتف جديد، ويمكنك حذفه في أي وقت.
• الوضع الليلي، وعملات الدول العربية.

المواعيد الافتراضية تقريبية. ارجع لدليل سيارتك وللمواعيد الرسمية للفحص التقني ورخصة السير والتأمين.

---

Car Care reminds you of everything your car needs on time and keeps its service history.

• Add one or more cars with the odometer reading, and update it with a tap.
• Ready items: oil change, tyres, inspection, registration, insurance, battery, brakes, or your own item.
• Each item can be due by date, by kilometres or both, and repeat every chosen number of months or kilometres.
• Clear colours: overdue in red, due soon in orange, fine in green, with days and kilometres left.
• Reminders 1, 3, 7, 14 or 30 days before the due date.
• Tap "Done now" after a service and the next due date is set for you, saved in the log with odometer and cost.
• Optional email account to back up your cars and their history and restore them on a new phone, deletable at any time.
• Dark mode and Arab currencies.

Default intervals are approximate. Check your car's manual and the official dates for inspection, registration and insurance.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |
| Personal info → Email address | Collected, not shared (Supabase stores it for us) | Account management, App functionality | Optional |
| App activity → Other user-generated content | Collected, not shared (backup copy on Supabase) | App functionality | Optional |

- Data encrypted in transit: **Yes**
- Users can request deletion: **Yes** (in app, and https://sebranialhachmi.github.io/delete-account.html)
- Nothing else leaves the device.

## حاسبة الصكة لألعاب الورق · `com.bilalapps.cardscores`

- Store title (ar): **حاسبة الصكة لألعاب الورق** (24/30) · (en): **Card Game Score Keeper** (22/30)
- Category: **Tools** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/card_scores.html
- Graphics: `store/assets/card_scores/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..05.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: internet only
- Reviewer notes: Score keeper for card games and dominoes played offline with real cards. No gameplay, no betting, no prizes.

**Short description (ar)** (68/80): احسب نقاط بلوت وطرنيب وكوت وهاند وتركس وغيرها، والتطبيق يعرف الفائز.

**Short description (en)** (80/80): Scores for Baloot, Tarneeb, Kout, Hand, Trix and more. The app finds the winner.

<details><summary>Full description (ar / en)</summary>

حاسبة الصكة تجمع حساب ألعاب الورق والدومينو في تطبيق واحد: اختر اللعبة، وأدخل نتيجة كل جولة، والحاسبة تجمع وتعرف الفائز.

• ألعاب جاهزة: بلوت، طرنيب، كوت، دومينو، هاند، كونكان، تركس، إستيميشن، سكرو، أو لعبة أخرى بقوانينك.
• فرق أو لاعبون (من 2 إلى 8)، مع كتابة الأسماء.
• قوانين الفوز حسب اللعبة: أول من يصل للحد، أو الأعلى أو الأقل بعد عدد جولات، أو الخروج عند الحد وآخر من يبقى يفوز.
• تغيير الحد أو عدد الجولات قبل البدء.
• أزرار سريعة للقيم الشائعة في كل لعبة، ودعم النقاط السالبة.
• عدّل جولة بالضغط عليها، واحذفها بالضغط المطوّل، وتراجع عن آخر جولة مع إمكانية إرجاعها.
• تنبيه عند التعادل في الصدارة لتلعبوا جولة فاصلة.
• إعلان الفائز، ومشاركة لوحة النتيجة كصورة.
• صكة جديدة بنفس اللاعبين مع عدّ الصكات لكل طرف.
• سجل الصكات المنتهية، وتقدر تفتح أي صكة سابقة للاطلاع.
• أكمل الصكة الحالية من الشاشة الرئيسية في أي وقت.

كل البيانات محفوظة على هاتفك، ولا يحتاج التطبيق إلى حساب.

---

Card Game Score Keeper brings scoring for many card games and dominoes into one app: pick the game, enter each round, and the app totals the points and finds the winner.

• Presets: Baloot, Tarneeb, Kout, Domino, Hand, Konkan, Trix, Estimation, Screw, or another game with your own rules.
• Teams or 2 to 8 players, with custom names.
• Win rules per game: first to the target, highest or lowest after a set number of rounds, or elimination at the limit with the last player standing.
• Change the target or number of rounds before you start.
• Quick buttons for common values in each game, and negative points.
• Tap a round to edit it, long-press to delete it, and undo the last round with a restore option.
• Tie-break notice when the lead is tied.
• Winner announcement, and share the scoreboard as an image.
• Rematch with the same players and a game counter per side.
• History of finished games, each viewable read-only.
• Resume the current game from the home screen.
• The app interface is in Arabic.

All data stays on your phone. No account needed.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## كم باقي: عداد المناسبات · `com.bilalapps.countdown`

- Store title (ar): **كم باقي: عداد المناسبات** (23/30) · (en): **Countdown Days: Event Timer** (27/30)
- Category: **Productivity** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/countdown_days.html
- Graphics: `store/assets/countdown_days/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..05.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: home screen widget
- Reviewer notes: Home screen widget (CountdownWidgetProvider). No reminders or notifications are sent.

**Short description (ar)** (79/80): عدّ تنازلي لرمضان والعيد والراتب والسفر، بالتاريخ الهجري أو الميلادي، مع ويدجت.

**Short description (en)** (80/80): Countdowns to Ramadan, Eid, payday and trips, Hijri or Gregorian, with a widget.

<details><summary>Full description (ar / en)</summary>

كم باقي يعرض لك كم يومًا بقي على كل مناسبة تهمك، مرتبة من الأقرب للأبعد.

• أضف أي مناسبة: السفر، الزواج، الاختبارات، أو أي موعد.
• أنواع التكرار: مرة واحدة، أو كل سنة ميلادية، أو كل سنة هجرية، أو كل شهر في يوم محدد مثل الراتب.
• مناسبات جاهزة: رمضان، عيد الفطر، يوم عرفة، عيد الأضحى، رأس السنة الهجرية، الراتب، اليوم الوطني السعودي، يوم التأسيس.
• أقرب مناسبة تظهر في بطاقة كبيرة أعلى الشاشة.
• أيقونة لكل مناسبة من 12 أيقونة.
• ويدجت للشاشة الرئيسية يعرض العدّ لمناسبة تختارها.
• عدّل أو احذف أي مناسبة بضغطة.
• الوضع الليلي.

مناسباتك محفوظة على هاتفك بلا حساب.

التواريخ الهجرية محسوبة بتقويم أم القرى، وقد تختلف يومًا عن الإعلان الرسمي برؤية الهلال.

---

Countdown Days shows how many days are left until every event that matters to you, sorted from nearest to farthest.

• Add any event: a trip, a wedding, exams or any date.
• Repeat options: once, every Gregorian year, every Hijri year, or monthly on a set day such as payday.
• Ready events: Ramadan, Eid al-Fitr, Day of Arafah, Eid al-Adha, Hijri New Year, payday, Saudi National Day and Founding Day.
• The nearest event is highlighted at the top.
• Pick an icon for each event from 12 icons.
• Home screen widget showing the countdown for the event you choose.
• Edit or delete any event with a tap.
• Dark mode. The app interface is in Arabic.

Your events stay on your phone. No account needed.

Hijri dates use the Umm al-Qura calendar and may differ by a day from the official moon-sighting announcement.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## حاسبة الخصم والنسبة المئوية · `com.bilalapps.discount`

- Store title (ar): **حاسبة الخصم والنسبة المئوية** (27/30) · (en): **Discount & Percent Calculator** (29/30)
- Category: **Tools** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/discount_calc.html
- Graphics: `store/assets/discount_calc/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..04.jpg`
- Financial features declaration: Calculator only
- Permissions shown on Play: internet only
- Reviewer notes: Offline discount and percentage calculator. No account and no data leaves the device.

**Short description (ar)** (78/80): اعرف السعر بعد الخصم وكم وفّرت، مع خصم إضافي والضريبة، وحسابات النسبة المئوية.

**Short description (en)** (79/80): See the price after discount and what you save, with extra discount, tax and %.

<details><summary>Full description (ar / en)</summary>

حاسبة الخصم تجيبك في ثانية: كم ستدفع بعد التخفيض؟

• السعر بعد الخصم: اكتب السعر الأصلي ونسبة الخصم، أو اختر نسبة جاهزة (10% إلى 70%)، فيظهر السعر الجديد وكم وفّرت ونسبة التوفير.
• خصم إضافي فوق الخصم: مثل 50% ثم 20% إضافية، فتعرف الخصم الحقيقي.
• أضف الضريبة: اكتب نسبة الضريبة في بلدك لترى المبلغ النهائي الذي ستدفعه، مع تفصيل السعر الأصلي وقيمة الخصم والضريبة والمجموع.
• النسبة المئوية: كم يساوي 15% من عدد، وعدد كم بالمئة من عدد آخر.
• الزيادة والنقص: نسبة التغيّر بين قيمتين، وزيادة عدد أو إنقاصه بنسبة، والسعر الأصلي قبل الخصم إذا عرفت السعر بعده.
• يقبل الأرقام العربية والإنجليزية، ويعمل بعملات الدول العربية.
• الوضع الليلي متاح، ولا حاجة لحساب.

---

Discount Calculator answers in a second: how much will you pay after the discount?

• Price after discount: enter the original price and discount, or tap a ready rate (10% to 70%), and see the new price, how much you save and the saving percentage.
• Extra discount on top: like 50% then an extra 20%, so you know the real discount.
• Add tax: enter your country's tax rate to see the final amount, with a breakdown of original price, discount, tax and total.
• Percentages: what is 15% of a number, and what percent one number is of another.
• Increase and decrease: percentage change between two values, increase or decrease a number by a percentage, and the original price before a discount.
• Accepts Arabic and English digits and works with Arab currencies.
• Dark mode included, no account needed.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## حاسبة الدومينو: سجل النقاط · `com.bilalapps.domino`

- Store title (ar): **حاسبة الدومينو: سجل النقاط** (26/30) · (en): **Domino Score Keeper** (19/30)
- Category: **Tools** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/domino.html
- Graphics: `store/assets/domino/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..05.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: internet only
- Reviewer notes: Score keeper for a physical domino game played offline. No gameplay, no betting, no prizes.

**Short description (ar)** (70/80): سجّل نقاط الدومينو للفرق أو الأفراد، واحسب نقاط الأحجار الباقية بضغطة.

**Short description (en)** (76/80): Keep domino scores for teams or players and count leftover tiles in one tap.

<details><summary>Full description (ar / en)</summary>

حاسبة الدومينو تغنيك عن الورقة والقلم في جلسات الدومينو: سجّل نقاط كل جولة، ويعلن التطبيق الفائز عند الوصول للحد.

• فريقان، أو لاعبان، أو 3 أو 4 لاعبين، مع كتابة الأسماء.
• الحد للفوز: 50 أو 100 أو 150 أو 200 أو 300، أو أي رقم تختاره.
• أضف النقاط بلمسة تحت الطرف الفائز، مع أزرار سريعة (+5 حتى +50).
• احسب من الأحجار الباقية: اضغط على أحجار الخاسرين من بين 28 حجرًا ويجمع التطبيق نقاطها.
• خيار تقريب نقاط الأحجار لأقرب 5 كما في بعض المجالس.
• علامة القفلة للجولة التي انتهت لأن لا أحد يقدر يلعب.
• عدّل أي جولة بالضغط عليها، أو تراجع عن آخر جولة.
• إعلان الفائز، ثم صكة ثانية بنفس الأسماء مع عدّ مرات فوز كل طرف.
• الصكات السابقة محفوظة مع النتيجة والتاريخ وعدد الجولات.
• مشاركة النتيجة نصًا مع الأصحاب.
• الوضع الليلي.

كل البيانات محفوظة على هاتفك، ولا يحتاج التطبيق إلى حساب.

---

Domino Score Keeper replaces pen and paper at your domino table: log each round and the app announces the winner when the target is reached.

• Two teams, or 2, 3 or 4 players, with custom names.
• Target of 50, 100, 150, 200 or 300 points, or any number you choose.
• Add points with one tap under the round winner, with quick buttons (+5 to +50).
• Count from leftover tiles: tap the losers' tiles out of all 28 and the app adds up the pips.
• Optional rounding of tile points to the nearest 5.
• Mark blocked rounds.
• Tap any round to edit it, or undo the last one.
• Winner announcement, then a rematch with the same names and a win counter per side.
• Past games saved with score, date and number of rounds.
• Share the score as text.
• Dark mode. The app interface is in Arabic.

All data stays on your phone. No account needed.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## حاسبة المعدل: بكالوريا وبيام · `com.bilalapps.gradecalc`

- Store title (ar): **حاسبة المعدل: بكالوريا وبيام** (28/30) · (en): **Grade Calc: BAC, BEM & GPA** (26/30)
- Category: **Education** · Target age: **13–15, 16–17, 18+** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/grade_calc.html
- Graphics: `store/assets/grade_calc/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..05.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: internet only
- Reviewer notes: Grade calculator for Algerian BAC/BEM exams and university GPA. Works fully offline with no account; marks are stored only on the device. Not affiliated with any government body.

**Short description (ar)** (73/80): احسب معدل البكالوريا حسب شعبتك، ومعدل البيام والفصل، والمعدل الجامعي GPA.

**Short description (en)** (78/80): Work out your BAC average by stream, your BEM and term averages, and your GPA.

<details><summary>Full description (ar / en)</summary>

حاسبة المعدل تحسب لك معدلك بسرعة وبالمعاملات، من المتوسط إلى الجامعة.

• معدل البكالوريا: اختر شعبتك (علوم تجريبية، رياضيات، تقني رياضي، تسيير واقتصاد، آداب وفلسفة، لغات أجنبية)، واكتب نقاطك من 20، فيظهر معدلك والتقدير ونتيجة النجاح، مع الأمازيغية كمادة اختيارية.
• معدل البيام (شهادة التعليم المتوسط): بالمعاملات المعتمدة، مع التربية التشكيلية والموسيقية كنقاط إضافية فوق 10، وحساب معدل الإنقاذ بالمعدل السنوي.
• معدل الفصل: أضف موادك ومعاملاتها لأي مستوى، واحسب معدل أي مادة من التقويم المستمر والفروض والاختبار.
• المعدل الجامعي GPA: بنظام الساعات من 5 أو من 4، مع المعدل التراكمي إن كتبت معدلك السابق وساعاتك المجتازة، وسلم التقديرات أمامك.
• يمكنك تعديل أي معامل بلمسة، وتصفير الخانات متى شئت.
• شارك معدلك مع أهلك وأصدقائك.
• نقاطك تبقى محفوظة على هاتفك، والوضع الليلي متاح.

التطبيق غير تابع لوزارة التربية أو لأي جهة حكومية أو جامعة. النتائج تقديرية: المعاملات مأخوذة من القرارات المنشورة ويمكنك تعديلها، فتحقق دائمًا من كشف نقاطك الرسمي.

---

Grade Calc works out your average with the right coefficients, from middle school to university.

• BAC average: pick your stream (experimental sciences, mathematics, technical maths, management and economics, literature and philosophy, foreign languages), enter your marks out of 20 and see your average, grade and pass result. Tamazight can be added as an optional subject.
• BEM average: with the published coefficients, art and music counted as bonus points above 10, and the rescue average using your yearly average.
• Term average: add your own subjects and coefficients for any level, and work out a subject's average from continuous assessment, tests and the exam.
• University GPA: credit hours on a 5 or 4 scale, with your cumulative GPA if you enter your previous GPA and hours, and the grade scale on screen.
• Edit any coefficient with a tap and clear the fields at any time.
• Share your average.
• Your marks stay saved on your phone. Dark mode included.

This app is not affiliated with the Ministry of Education or any government body or university. Results are estimates: coefficients come from published decisions and can be edited, so always check your official report card.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## حديث اليوم · `com.bilalapps.hadith`

- Store title (ar): **حديث اليوم** (10/30) · (en): **Daily Hadith** (12/30)
- Category: **Books & Reference** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/hadith_daily.html
- Graphics: `store/assets/hadith_daily/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..04.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: home screen widget
- Reviewer notes: Content is in Arabic. The app works offline and requests no special permissions. Includes a home screen widget showing the hadith of the day.

**Short description (ar)** (76/80): حديث نبوي قصير كل يوم مع من رواه، وأداة للشاشة الرئيسية، واحفظ وشارك ما تحب.

**Short description (en)** (80/80): A short hadith every day with its narrator, a home screen widget and favourites.

<details><summary>Full description (ar / en)</summary>

حديث اليوم يضع أمامك كل يوم حديثًا نبويًا قصيرًا تقرؤه في لحظة وتعمل به.

• حديث جديد كل يوم، مع ذكر من رواه كما في التطبيق: متفق عليه، رواه البخاري، رواه مسلم، رواه الترمذي، رواه أبو داود، رواه ابن ماجه.
• أداة للشاشة الرئيسية تعرض حديث اليوم دون فتح التطبيق.
• تنقّل بين الأحاديث بالسابق والتالي، وارجع إلى حديث اليوم بضغطة.
• كل الأحاديث في قائمة واحدة مع البحث بكلمة.
• احفظ الأحاديث التي تحبها في محفوظاتك.
• انسخ الحديث أو شاركه مع أهلك وأصحابك.
• يعمل بلا إنترنت، ولا يحتاج حسابًا.
• الوضع الليلي.

الأحاديث مختارة من الصحيحين والسنن مع ذكر من رواها، وقد تختلف ألفاظ بعض الروايات يسيرًا.

---

Daily Hadith shows you a short hadith of the Prophet every day, in Arabic, quick to read and act on.

• A new hadith each day, with the collection it is narrated in as shown in the app (agreed upon, Bukhari, Muslim, Tirmidhi, Abu Dawud, Ibn Majah).
• Home screen widget that shows today's hadith without opening the app.
• Browse with previous and next, and jump back to today's hadith in one tap.
• All hadiths in one list with word search.
• Save the hadiths you love to your favourites.
• Copy or share a hadith with family and friends.
• Works offline, no account needed.
• Dark mode.

The hadiths are selected from the two Sahihs and the Sunan, with their narrators named. The wording of some narrations may differ slightly.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## التاريخ الهجري وحساب العمر · `com.bilalapps.hijriage`

- Store title (ar): **التاريخ الهجري وحساب العمر** (26/30) · (en): **Hijri Date & Age Calculator** (27/30)
- Category: **Tools** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/hijri_age.html
- Graphics: `store/assets/hijri_age/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..04.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: internet only
- Reviewer notes: —

**Short description (ar)** (76/80): تاريخ اليوم بالهجري والميلادي، وتحويل التاريخ، وحساب عمرك بالضبط بالتقويمين.

**Short description (en)** (71/80): Today's Hijri and Gregorian date, a date converter, and your exact age.

<details><summary>Full description (ar / en)</summary>

التاريخ الهجري يجمع لك تاريخ اليوم وتحويل التواريخ وحساب العمر في مكان واحد.

• تاريخ اليوم بالهجري بتقويم أم القرى مع الميلادي واسم اليوم.
• المناسبات القادمة وكم يومًا بقي عليها: رأس السنة الهجرية، عاشوراء، بداية رمضان، عيد الفطر، يوم عرفة، عيد الأضحى.
• تحويل من الميلادي إلى الهجري، ومن الهجري إلى الميلادي، مع اسم اليوم (من 1356 إلى 1500 هـ).
• حساب العمر بالسنوات والشهور والأيام بالميلادي والهجري.
• كم يومًا وأسبوعًا عشت، واليوم الذي ولدت فيه.
• عيد ميلادك القادم وكم يومًا بقي عليه.
• مشاركة عمرك مع الأصحاب.
• الوضع الليلي.

تاريخ ميلادك محفوظ على هاتفك فقط.

التواريخ محسوبة بتقويم أم القرى، وقد تختلف المناسبات يومًا حسب رؤية الهلال.

---

Hijri Date brings today's date, a date converter and an age calculator together.

• Today's Hijri date (Umm al-Qura calendar) with the Gregorian date and weekday.
• Upcoming occasions with days left: Hijri New Year, Ashura, start of Ramadan, Eid al-Fitr, Day of Arafah, Eid al-Adha.
• Convert Gregorian to Hijri and Hijri to Gregorian, with the weekday (1356 to 1500 AH).
• Exact age in years, months and days, in both calendars.
• Days and weeks lived, and the weekday you were born.
• Your next birthday and days left until it.
• Share your age.
• Dark mode. The app interface is in Arabic.

Your birth date stays on your phone only.

Dates use the Umm al-Qura calendar; occasions may differ by a day depending on moon sighting.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## إمساكية رمضان 1448 · `com.bilalapps.imsakiya`

- Store title (ar): **إمساكية رمضان 1448** (18/30) · (en): **Ramadan Imsakiya 1448** (21/30)
- Category: **Lifestyle** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/imsakiya.html
- Graphics: `store/assets/imsakiya/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..05.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: notifications, approximate location, home screen widget
- Reviewer notes: Approximate location (ACCESS_COARSE_LOCATION) is optional and used only on the device to calculate prayer times when the user taps 'use my location'; a city can be picked from a list instead. Notifications are optional suhoor/iftar reminders. No account is needed.

**Short description (ar)** (76/80): أوقات الإمساك والإفطار لمدينتك بلا إنترنت، مع عد تنازلي وختمة القرآن وأدعية.

**Short description (en)** (78/80): Imsak and iftar times for your city, offline, plus a countdown and khatma log.

<details><summary>Full description (ar / en)</summary>

إمساكية رمضان 1448 لمدينتك على هاتفك، تعمل بلا إنترنت.

• اليوم: عدّ تنازلي للإمساك والإفطار، ورقم اليوم من رمضان، ونسبة ما مضى من صيام اليوم، وأوقات الصلوات الخمس مع إبراز الصلاة التالية.
• الإمساكية كاملة: جدول ثلاثين يومًا فيه الإمساك والفجر والمغرب لكل يوم، مع تمييز اليوم الحالي، ومشاركة الجدول نصًا مع أهلك.
• مدينتك أو موقعك: اختر من مدن الدول العربية، أو استعمل موقعك التقريبي مرة واحدة لحساب الأوقات.
• طريقة الحساب: أم القرى ورابطة العالم الإسلامي والهيئة المصرية ووزارات الجزائر والمغرب وغيرها، مع خيار العصر على المذهب الحنفي ونظام 24 ساعة.
• تعديل بالدقائق: الإمساك قبل الفجر، وتعديل الفجر والمغرب، وتقديم بداية رمضان أو تأخيرها يومًا حسب إعلان بلدك.
• تنبيه السحور وتنبيه قرب الإفطار بالوقت الذي تختاره.
• ختمتي: تابع ختمة القرآن جزءًا جزءًا، واحفظ عدد ختماتك.
• أحاديث وأدعية رمضان مع مصدرها، تنسخها أو تشاركها.
• ودجت للشاشة الرئيسية يعرض إمساك اليوم وإفطاره.
• الوضع الليلي.

الأوقات محسوبة فلكيًا لمدينتك وقد تختلف دقائق قليلة عن المسجد أو الإمساكية الرسمية في بلدك، فقارنها معها، ويمكنك تعديلها بالدقائق من الإعدادات.

---

The Ramadan 1448 timetable for your city, working offline on your phone.

• Today: a countdown to imsak and iftar, the day of Ramadan, how much of today's fast has passed, and the five prayer times with the next one highlighted.
• Full timetable: 30 days of imsak, fajr and maghrib, today highlighted, shareable as text.
• Your city or your location: pick from cities across the Arab world, or use your approximate location once.
• Calculation methods: Umm al-Qura, Muslim World League, Egyptian Authority, Algeria, Morocco and more, plus Hanafi asr and 24-hour clock.
• Adjust by minutes: imsak before fajr, fajr and maghrib offsets, and shift the start of Ramadan by a day to match your country's announcement.
• Suhoor and near-iftar reminders at the time you choose.
• Khatma tracker: mark each juz of the Quran as you finish it and keep count of completed khatmas.
• Ramadan hadiths and duas with their sources, to copy or share.
• Home screen widget with today's imsak and iftar.
• Dark mode.

Times are calculated astronomically for your city and may differ by a few minutes from your local mosque or your country's official timetable. Compare them and adjust by minutes in settings.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Processed only on device (not "collected"): approximate location

## الجمعية: الأدوار والدفعات · `com.bilalapps.jamiya`

- Store title (ar): **الجمعية: الأدوار والدفعات** (25/30) · (en): **Jamiya: Group Savings Tracker** (29/30)
- Category: **Finance** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/jamiya.html
- Graphics: `store/assets/jamiya/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..04.jpg`
- Financial features declaration: Savings-circle tracker only (never holds or moves money)
- Permissions shown on Play: notifications
- Reviewer notes: Tracker for informal rotating savings circles (jamiya). The app only records who paid and whose turn it is; it never holds, moves or transfers money and has no payment features. Data is stored on the device only. Notifications are used for the optional payout day reminder.

**Short description (ar)** (78/80): نظّم جمعيتك الشهرية: الأعضاء وأدوار الاستلام، من دفع ومن تأخر، وتذكير بالموعد.

**Short description (en)** (74/80): Track your savings circle: members, payout order, who paid, and reminders.

<details><summary>Full description (ar / en)</summary>

الجمعية (القطة الشهرية) تطبيق بسيط لمتابعة جمعيتك مع الأهل أو الزملاء أو الجيران، بدون دفتر ولا نسيان.

• أنشئ جمعية بالاسم والقسط الشهري لكل عضو وأول شهر ويوم الاستلام.
• أضف الأعضاء دفعة واحدة بأسماء مفصولة بفاصلة، ورتّب أدوار الاستلام بالسحب.
• شاشة لكل جمعية: كم يستلم صاحب كل دور، ومن الدور الحالي، وتاريخ كل دور، وكم دفع في كل شهر.
• في كل شهر علّم من دفع ومن لم يدفع، وسجّل أن المبلغ سُلّم لصاحب الدور.
• شارك حالة الشهر في رسالة: من يستلم ومن لم يُسجَّل دفعه.
• تذكير يوم الاستلام الساعة 10 صباحًا، ويمكنك إيقافه لكل جمعية.
• تابع أكثر من جمعية في وقت واحد، مع عملات الخليج والدول العربية.
• بياناتك محفوظة على هاتفك فقط، والوضع الليلي متاح.

التطبيق للمتابعة فقط: لا يحوّل أموالًا ولا يحتفظ بها، ولا يتصل بأي بنك.

---

Jamiya helps you keep track of a monthly savings circle (jamiya) with family, colleagues or neighbours, without a paper notebook.

• Create a circle with its name, monthly amount per member, first month and payout day.
• Add members in one go with comma-separated names, and drag to set the payout order.
• A page per circle: the payout per turn, the current turn, the date of each turn and how many paid each month.
• Each month, tick who paid and mark when the money was handed to that turn's member.
• Share the month's status as a message: who receives and who hasn't paid yet.
• Payout day reminder at 10 am, which you can turn off per circle.
• Track several circles at once, with Gulf and Arab currencies.
• Your data stays on your phone. Dark mode included.

This app only tracks: it never holds or moves money and does not connect to any bank.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## حاسبة التمويل: القسط والأرباح · `com.bilalapps.loancalc`

- Store title (ar): **حاسبة التمويل: القسط والأرباح** (29/30) · (en): **Loan Calc: Installment & APR** (28/30)
- Category: **Finance** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/loan_calc.html
- Graphics: `store/assets/loan_calc/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..04.jpg`
- Financial features declaration: Loan calculator only (no loans offered, brokered or advertised)
- Permissions shown on Play: internet only
- Reviewer notes: Offline loan/finance calculator only. It does not offer, broker or advertise loans, collects no personal or financial data, and has no account. The listing and the app state that it is not a bank and results are estimates.

**Short description (ar)** (79/80): احسب القسط الشهري وإجمالي الأرباح والنسبة الفعلية، واعرف كم تقدر تتموّل براتبك.

**Short description (en)** (77/80): Monthly installment, total profit and real APR, plus how much you can borrow.

<details><summary>Full description (ar / en)</summary>

حاسبة التمويل تساعدك تفهم أي عرض تمويل قبل أن توقّع.

• القسط الشهري: اكتب مبلغ التمويل ونسبة الربح السنوية والمدة بالسنوات، واختر نسبة ثابتة أو رصيدًا متناقصًا، فيظهر القسط الشهري وإجمالي الأرباح وإجمالي السداد.
• النسبة الفعلية السنوية (APR): قارن النسبة الثابتة التي تُعلن بالنسبة الفعلية التي تدفعها حقًا.
• الرسوم الإدارية: أضف نسبتها (بحد أعلى 5,000) واعرف التكلفة الكاملة للتمويل.
• جدول السداد: لكل شهر الأصل والربح والرصيد المتبقي.
• كم أقدر أتموّل؟: من صافي راتبك وأقساطك الحالية ونسبة الاستقطاع، اعرف أقصى قسط وأقصى مبلغ تمويل تقريبي.
• شارك ملخص الحساب بلمسة.
• أرقامك تبقى محفوظة على هاتفك، والوضع الليلي متاح.

التطبيق ليس بنكًا ولا جهة تمويل ولا يقدّم عروضًا أو قروضًا. الحساب تقديري للمقارنة فقط، فاطلب عرض السعر الرسمي من جهة التمويل قبل التوقيع.

---

Loan Calc helps you understand any finance offer before you sign.

• Monthly installment: enter the amount, annual profit rate and term in years, choose flat rate or reducing balance, and see the monthly installment, total profit and total repayment.
• Effective annual rate (APR): compare the advertised flat rate with the rate you really pay.
• Admin fee: add its percentage (capped at 5,000) and see the full cost of the finance.
• Repayment schedule: principal, profit and remaining balance for every month.
• How much can I borrow?: from your net salary, current installments and deduction ratio, see the maximum installment and the approximate maximum amount.
• Share a summary with a tap.
• Your numbers stay saved on your phone. Dark mode included.

This app is not a bank or lender and does not offer loans. Results are estimates for comparison only; ask the lender for an official quote before signing.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## عجلة القرعة: قرّر بلفّة · `com.bilalapps.luckywheel`

- Store title (ar): **عجلة القرعة: قرّر بلفّة** (23/30) · (en): **Decision Wheel & Name Picker** (28/30)
- Category: **Entertainment** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/lucky_wheel.html
- Graphics: `store/assets/lucky_wheel/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..05.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: internet only
- Reviewer notes: Random picker for everyday decisions. No betting, no stakes, no prizes, no real money or virtual currency.

**Short description (ar)** (72/80): مين يدفع؟ وش نتغدى؟ اكتب الخيارات ولفّ العجلة، أو اسحب قرعة بعدة فائزين.

**Short description (en)** (74/80): Who pays? What to eat? Add your options and spin, or draw several winners.

<details><summary>Full description (ar / en)</summary>

عجلة القرعة تساعدك تقرر بعدل في المواقف اليومية: اكتب الأسماء أو الخيارات، واضغط لفّ، وتتوقف العجلة على النتيجة.

• عجلة ملوّنة تدور مع اهتزاز خفيف عند كل قطعة، ونافذة تعرض النتيجة.
• قوائم جاهزة للبداية: مين يدفع الحساب؟ وش نتغدى اليوم؟ نعم أو لا.
• أنشئ قوائمك الخاصة واحفظ أكثر من قائمة، وعدّلها أو احذفها متى شئت.
• خيار إخراج الفائز بعد كل لفّة، مفيد للقرعة والترتيب، مع إرجاع كل الأسماء بضغطة.
• قرعة بعدة فائزين: اختر عدد الفائزين واسحب، أو رتّب كل الأسماء عشوائيًا.
• مشاركة نتيجة القرعة مع الأصحاب.
• الوضع الليلي.

قوائمك محفوظة على هاتفك بلا حساب.

العجلة للتسلية واتخاذ القرارات البسيطة فقط، ولا تُستعمل في المراهنات أو القمار.

---

Decision Wheel helps you decide fairly in everyday moments: type names or options, tap spin, and the wheel stops on the result.

• Colorful spinning wheel with light haptic ticks and a result dialog.
• Starter lists: who pays the bill, what to eat today, yes or no.
• Create and save your own lists, edit or delete them anytime.
• Optional removal of the winner after each spin, handy for draws and ordering, with one tap to restore all names.
• Multi-winner draw: choose how many winners, or shuffle the whole list.
• Share the draw result.
• Dark mode. The app interface is in Arabic.

Your lists stay on your phone. No account needed.

The wheel is for fun and simple decisions only. It must not be used for betting or gambling.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## القبلة ومواقيت الصلاة · `com.bilalapps.qibla`

- Store title (ar): **القبلة ومواقيت الصلاة** (21/30) · (en): **Qibla & Prayer Times** (20/30)
- Category: **Lifestyle** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/qibla.html
- Graphics: `store/assets/qibla/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..05.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: notifications, approximate location
- Reviewer notes: Approximate location (ACCESS_COARSE_LOCATION) is optional and used only on the device to compute prayer times and qibla direction when the user taps 'use my current location'; a city can be picked from a list instead. The compass uses the phone's magnetometer and accelerometer (no permission needed). Notifications are optional prayer-time alerts. No account is needed.

**Short description (ar)** (79/80): بوصلة القبلة وأوقات الصلاة لمدينتك بلا إنترنت، مع جدول الشهر وتنبيه دخول الوقت.

**Short description (en)** (78/80): Qibla compass and prayer times for your city, offline, with monthly timetable.

<details><summary>Full description (ar / en)</summary>

اتجاه القبلة وأوقات الصلاة لمدينتك على هاتفك، والحساب كله يتم بلا إنترنت.

• مواقيت اليوم: الفجر والشروق والظهر والعصر والمغرب والعشاء، والصلاة القادمة بعدّ تنازلي، مع التاريخ الهجري.
• اتجاه القبلة: بوصلة تدور مع هاتفك وسهم يشير إلى الكعبة، مع زاوية القبلة من الشمال والمسافة إلى مكة، واهتزاز خفيف عندما تصبح باتجاه القبلة. إن لم يكن في هاتفك حساس بوصلة نعرض لك الزاوية لتستعملها.
• جدول الشهر: أوقات الصلوات لكل أيام الشهر، تتنقل بين الأشهر وتشارك الجدول نصًا.
• تنبيه دخول الوقت: اختر الصلوات التي تريد التنبيه لها.
• مدينتك أو موقعك: اختر بلدك ومدينتك من القائمة، أو استعمل موقعك التقريبي.
• طريقة الحساب: أم القرى ورابطة العالم الإسلامي والهيئة المصرية ووزارات الجزائر والمغرب وغيرها، مع العصر على المذهب الحنفي ونظام 24 ساعة.
• تعديل الفجر والمغرب بالدقائق ليوافق تقويم بلدك.
• الوضع الليلي.

الأوقات محسوبة فلكيًا لمدينتك وقد تختلف دقائق قليلة عن المسجد أو التقويم الرسمي في بلدك، ويمكنك تعديلها بالدقائق. البوصلة تتأثر بالمعادن والمغناطيس القريب، فابتعد عنها للحصول على اتجاه أدق.

---

Qibla direction and prayer times for your city, all calculated on your phone without internet.

• Today's times: fajr, sunrise, dhuhr, asr, maghrib and isha, with a countdown to the next prayer and the Hijri date.
• Qibla direction: a compass that turns with your phone and an arrow pointing to the Kaaba, with the qibla angle from north, the distance to Makkah, and a light vibration when you face the qibla. If your phone has no compass sensor, the angle is shown so you can still use it.
• Monthly timetable: prayer times for every day of the month, browse months and share the table as text.
• Prayer alerts: choose which prayers notify you when their time begins.
• Your city or location: pick your country and city from the list, or use your approximate location.
• Calculation methods: Umm al-Qura, Muslim World League, Egyptian Authority, Algeria, Morocco and more, plus Hanafi asr and 24-hour clock.
• Adjust fajr and maghrib by minutes to match your local timetable.
• Dark mode.

Times are calculated astronomically for your city and may differ by a few minutes from your local mosque or official timetable; you can adjust them by minutes. The compass is affected by nearby metal and magnets, so keep away from them for a more accurate direction.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Processed only on device (not "collected"): approximate location

## ماسح QR والباركود · `com.bilalapps.qrscanner`

- Store title (ar): **ماسح QR والباركود** (17/30) · (en): **QR & Barcode Scanner** (20/30)
- Category: **Tools** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/qr_scanner.html
- Graphics: `store/assets/qr_scanner/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..04.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: camera
- Reviewer notes: The camera is used only to scan QR codes and barcodes on the device; no photos or video are saved or uploaded. 'Scan from photo' uses the system image picker to read a code from one image the user selects, processed on the device. Scan history is stored locally. No account is needed.

**Short description (ar)** (76/80): امسح رموز QR والباركود بالكاميرا أو من صورة، واحفظ السجل، وأنشئ رمزك وشاركه.

**Short description (en)** (80/80): Scan QR codes and barcodes with the camera or from a photo, and create your own.

<details><summary>Full description (ar / en)</summary>

ماسح QR والباركود يقرأ الرمز في لحظة، ويعرض لك محتواه بوضوح قبل أن تفتحه.

• امسح بالكاميرا رموز QR وأنواع الباركود الشائعة (EAN وUPC وCode 128 وData Matrix وغيرها)، مع زر الفلاش في المكان المظلم.
• امسح من صورة: اختر صورة فيها رمز من المعرض.
• افتح بأمان: نعرض اسم الموقع والرابط كاملًا قبل فتحه، وننبّهك إن كان الرابط غير مشفّر أو فيه حروف قد تقلّد موقعًا معروفًا.
• شبكات الواي فاي: اسم الشبكة وكلمة المرور ونوع الحماية، وانسخ كلمة المرور بضغطة.
• إجراء مناسب لكل نوع: اتصل بالرقم، افتح البريد أو الرسالة أو الموقع على الخريطة، أو ابحث عن رقم المنتج.
• السجل: كل ما تمسحه أو تنشئه محفوظ على هاتفك، مع المفضلة والحذف بالسحب.
• أنشئ رمز QR لرابط أو شبكة واي فاي أو رقم هاتف أو نص، وشاركه صورة.
• انسخ أو شارك أي نتيجة.
• الوضع الليلي.

---

QR & Barcode Scanner reads a code in a moment and shows you clearly what it contains before you open it.

• Scan QR codes and common barcodes (EAN, UPC, Code 128, Data Matrix and more) with the camera, with a flashlight button for dark places.
• Scan from a photo: pick an image with a code from your gallery.
• Open safely: see the site name and full link before opening, with a warning for unencrypted links or names that may imitate a known site.
• Wi-Fi codes: network name, password and security type, copy the password in one tap.
• The right action for each type: call a number, open an email, message or map location, or search a product number.
• History: everything you scan or create is kept on your phone, with favourites and swipe to delete.
• Create a QR code for a link, Wi-Fi network, phone number or text, and share it as an image.
• Copy or share any result.
• Dark mode.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Processed only on device (not "collected"): camera frames, photos

## عداد الركعات · `com.bilalapps.rakat`

- Store title (ar): **عداد الركعات** (12/30) · (en): **Rakat Counter** (13/30)
- Category: **Lifestyle** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/rakat_counter.html
- Graphics: `store/assets/rakat_counter/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..04.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: internet only
- Reviewer notes: The app keeps the screen awake (wake lock) only while the counter screen is open during prayer, and uses vibration feedback. No account, no location, no notifications.

**Short description (ar)** (80/80): ضع الهاتف أمامك والمس الشاشة عند كل سجدة، فيعرض لك رقم الركعة ويهتز عند كل ركعة.

**Short description (en)** (79/80): Place your phone in front of you and tap at each sujood to keep count of rakat.

<details><summary>Full description (ar / en)</summary>

عداد الركعات يساعدك على تذكّر عدد الركعات في صلاتك، خاصة إن كنت تسهو كثيرًا أو تعلّم أطفالك الصلاة.

• اختر الصلاة: الفجر والظهر والعصر والمغرب والعشاء، والسنة أو النافلة، والوتر، أو أدخل عددًا آخر من الركعات.
• ضع الهاتف أمامك على السجادة، والشاشة كلها زر كبير: المسها عند كل سجدة، وكل سجدتين ركعة.
• رقم الركعة الحالية كبير وواضح، مع دائرتين تبيّنان السجدات في الركعة.
• يخبرك بالتشهد الأول بعد الركعة الثانية في الصلاة الثلاثية والرباعية، وبالتشهد الأخير عند إكمال الصلاة.
• اهتزاز عند كل ركعة واهتزاز أقوى عند نهاية الصلاة.
• الشاشة لا تنطفئ أثناء الصلاة.
• تراجع عن سجدة أو ابدأ من جديد بضغطة.
• عدد الصلوات التي عددتها اليوم.
• يعمل بلا إنترنت، والوضع الليلي متاح.

العداد يساعد على التذكر فقط. عند الشك في الصلاة اتبع ما تعلمته من أحكام سجود السهو.

---

Rakat Counter helps you remember how many rakat you have prayed, useful if you often forget or while teaching children to pray.

• Choose the prayer: fajr, dhuhr, asr, maghrib, isha, a sunnah or voluntary prayer, witr, or any other number of rakat.
• Place the phone in front of you on the prayer mat; the whole screen is one big button. Tap at each sujood, and every two make a rakah.
• The current rakah is shown large and clear, with two circles for the sujood in that rakah.
• Tells you when to sit for the first tashahhud in three and four rakah prayers, and for the final tashahhud at the end.
• A vibration at each rakah and a stronger one when the prayer is complete.
• The screen stays on during the prayer.
• Undo a sujood or start over in one tap.
• See how many prayers you counted today.
• Works offline, with dark mode.

The counter is only a memory aid. If in doubt during prayer, follow the rulings you have learned about sujood as-sahw.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## حاسبات سعودية · `com.bilalapps.saudicalc`

- Store title (ar): **حاسبات سعودية** (13/30) · (en): **Saudi Calcs: EOS, VAT & GOSI** (28/30)
- Category: **Finance** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/saudi_calcs.html
- Graphics: `store/assets/saudi_calcs/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..04.jpg`
- Financial features declaration: Calculators only
- Permissions shown on Play: internet only
- Reviewer notes: Offline calculators for Saudi end of service award, 15% VAT and GOSI contributions. No account and no data collected. Not affiliated with any government body; the app and listing say results are estimates.

**Short description (ar)** (78/80): احسب مكافأة نهاية الخدمة وضريبة القيمة المضافة 15% وخصم التأمينات وصافي راتبك.

**Short description (en)** (78/80): End of service award, 15% VAT, GOSI deductions and net salary in Saudi riyals.

<details><summary>Full description (ar / en)</summary>

حاسبات سعودية تجمع لك ثلاث حاسبات يومية في تطبيق واحد خفيف، بالريال السعودي.

• مكافأة نهاية الخدمة: اكتب آخر أجر شهري وتاريخ المباشرة وتاريخ الانتهاء، واختر سبب انتهاء العلاقة (انتهاء العقد أو إنهاء صاحب العمل، الاستقالة، أو حالات المادة 87)، فتظهر لك مدة الخدمة والمكافأة الكاملة والنسبة المستحقة والمبلغ التقريبي.
• ضريبة القيمة المضافة 15%: أضف الضريبة إلى السعر، أو استخرجها من سعر شامل للضريبة، مع قيمة الضريبة والسعر قبلها وبعدها.
• التأمينات وصافي الراتب: اكتب الراتب الأساسي وبدل السكن والبدلات الأخرى، واختر سعودي أو غير سعودي، والنظام القديم أو الجديد لمن سُجل أول مرة من 3 يوليو 2024، فتعرف خصم الموظف ونصيب صاحب العمل ومجموع الاشتراك وصافي راتبك.
• يقبل الأرقام العربية والإنجليزية.
• يعمل دون إنترنت ودون حساب، والوضع الليلي متاح.

التطبيق غير تابع لأي جهة حكومية، والنتائج تقديرية للاسترشاد فقط. تحقق من المبالغ الرسمية في منصات وزارة الموارد البشرية والتأمينات الاجتماعية وهيئة الزكاة والضريبة والجمارك.

---

Saudi Calcs puts three everyday calculators in one light app, in Saudi riyals.

• End of service award: enter your last monthly wage, start and end dates and the reason the job ended (contract end or employer termination, resignation, or Article 87 cases) to see your service length, the full award, the share you are entitled to and the estimated amount.
• 15% VAT: add VAT to a price or extract it from a VAT-inclusive price, with the VAT amount and the price before and after.
• GOSI and net salary: enter basic salary, housing and other allowances, choose Saudi or non-Saudi and the old or new system (first registered from 3 July 2024) to see the employee deduction, the employer share, the total contribution and your net salary.
• Accepts Arabic and English digits.
• Works offline with no account. Dark mode included.

This app is not affiliated with any government body. Results are estimates for guidance only. Check official amounts on the platforms of the Ministry of Human Resources, GOSI and ZATCA.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## تقويم الدوام: دوامك وراحتك · `com.bilalapps.shifts`

- Store title (ar): **تقويم الدوام: دوامك وراحتك** (26/30) · (en): **Shift Calendar: Work & Off** (26/30)
- Category: **Productivity** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/shift_calendar.html
- Graphics: `store/assets/shift_calendar/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..04.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: notifications, home screen widget
- Reviewer notes: Offline shift calendar with no account. Notifications are used only for optional reminders before shifts (user turns them on). Includes a home screen widget that shows today's shift and the next days.

**Short description (ar)** (74/80): تقويم ورديات بالألوان: اعرف أيام دوامك وراحتك لأشهر قادمة، مع تذكير وودجت.

**Short description (en)** (77/80): A colour shift calendar: your work and off days months ahead, with reminders.

<details><summary>Full description (ar / en)</summary>

تقويم الدوام لكل من يعمل بنظام الورديات: تمريض، أمن، مصانع، شركات النفط، الدفاع المدني وغيرها.

• اختر نمطًا جاهزًا: 4 أيام دوام و4 راحة، يوم ويوم، نهار وليل ثم يومان راحة، يومان نهار ويومان ليل و4 راحة، صباحي ومسائي وليلي بالتناوب، 5 أيام ويومان، 6 أيام ويوم، أو 24 ساعة ثم يومان راحة.
• أو كوّن نمطك يومًا بيوم (حتى 42 يومًا في الدورة).
• حدد اليوم الأول في الدورة، ويُحسب دوامك لأي شهر قادم.
• الصفحة الرئيسية تخبرك: دوامك اليوم ووقته، وغدًا، وأقرب يوم راحة.
• شهرك بالألوان: نهاري ومسائي وليلي وراحة، مع عدد أيام كل نوع في الشهر.
• اضغط أي يوم لتغييره إلى إجازة أو مبادلة، واكتب ملاحظة (مثل: بدّلت مع زميل).
• حدد وقت بداية كل وردية، وخذ تذكيرًا قبل الدوام بنصف ساعة أو ساعة أو ساعتين أو 12 ساعة.
• ودجت على الشاشة الرئيسية يعرض دوام اليوم والأيام القادمة.
• سمِّ تقويمك (مثل: دوام المستشفى)، والوضع الليلي متاح.
• بياناتك محفوظة على هاتفك فقط، دون حساب.

---

Shift Calendar is for anyone who works shifts: nurses, security, factories, oil and gas, civil defence and more.

• Pick a ready pattern: 4 on 4 off, one on one off, day then night then 2 off, 2 days 2 nights 4 off, rotating morning, evening and night, 5 on 2 off, 6 on 1 off, or 24 hours then 2 off.
• Or build your own pattern day by day (up to 42 days per cycle).
• Set the first day of the cycle and your shifts are worked out for any month ahead.
• The home screen shows today's shift and start time, tomorrow, and your next day off.
• Your month in colour: day, evening, night and off, with a count of each per month.
• Tap any day to change it to leave or a swap, and add a note.
• Set each shift's start time and get a reminder 30 minutes, 1 hour, 2 hours or 12 hours before.
• Home screen widget showing today's shift and the next days.
• Name your calendar. Dark mode included.
• Your data stays on your phone, with no account.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## المسبحة: عداد الأذكار · `com.bilalapps.tasbih`

- Store title (ar): **المسبحة: عداد الأذكار** (21/30) · (en): **Tasbih: Dhikr Counter** (21/30)
- Category: **Lifestyle** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/tasbih.html
- Graphics: `store/assets/tasbih/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..05.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: internet only
- Reviewer notes: —

**Short description (ar)** (67/80): مسبحة إلكترونية: اضغط في أي مكان للعدّ، مع هدف واهتزاز وإحصاء يومي.

**Short description (en)** (79/80): Digital tasbih: tap anywhere to count, with targets, vibration and daily stats.

<details><summary>Full description (ar / en)</summary>

المسبحة عداد بسيط للأذكار: دائرة كبيرة تعدّ مع كل ضغطة، وتقدر تضغط في أي مكان منها بدون ما تنظر.

• أذكار جاهزة: سبحان الله، الحمد لله، الله أكبر، لا إله إلا الله، أستغفر الله، وغيرها.
• أضف أذكارك الخاصة، واحذفها بالضغط المطوّل.
• الهدف: 33 أو 100 أو 1000 أو بلا هدف، أو أي عدد تكتبه، مع حلقة تقدّم ورقم الدورة.
• تنبيه عند إكمال الهدف، واهتزاز خفيف مع كل ضغطة يمكنك إيقافه.
• زر تصفير للعداد.
• إحصاء: كم ذكرت اليوم، وخلال آخر سبعة أيام، وعدد الأيام المتتالية.
• يحفظ العدّ تلقائيًا، فتكمل من حيث توقفت.
• الوضع الليلي.

كل شيء محفوظ على هاتفك بلا حساب.

---

Tasbih is a simple dhikr counter: a large circle counts with every tap, and you can tap anywhere on it without looking.

• Ready adhkar such as Subhan Allah, Alhamdulillah, Allahu Akbar, La ilaha illallah and Astaghfirullah.
• Add your own adhkar, and long-press to delete them.
• Target: 33, 100, 1000, none, or any number, with a progress ring and round number.
• Notice when you complete the target, and a light vibration on each tap that you can turn off.
• Reset button.
• Stats: count today, over the last seven days, and your streak of days.
• Your count is saved automatically so you continue where you stopped.
• Dark mode. The app interface is in Arabic.

Everything stays on your phone. No account needed.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## صندوق الأدوات: ميزان وبوصلة · `com.bilalapps.toolbox`

- Store title (ar): **صندوق الأدوات: ميزان وبوصلة** (27/30) · (en): **Toolbox: Level & Compass** (24/30)
- Category: **Tools** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/toolbox.html
- Graphics: `store/assets/toolbox/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..05.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: internet only
- Reviewer notes: The flashlight only switches the camera flash LED on and off (torch mode); the app does not take photos or video. The level and compass use the accelerometer and magnetometer (no permission needed). No account, no location.

**Short description (ar)** (65/80): ميزان ماء ومسطرة وبوصلة وكشاف في تطبيق واحد خفيف يعمل بلا إنترنت.

**Short description (en)** (80/80): Spirit level, ruler, compass and flashlight in one light app that works offline.

<details><summary>Full description (ar / en)</summary>

صندوق الأدوات يجمع أربع أدوات يومية في تطبيق واحد خفيف.

• ميزان الماء: ضع الهاتف على السطح لترى الفقاعة وميلان الاتجاهين بالدرجات، أو ضع حافته على السطح لقياس ميل واحد. يهتز خفيفًا عندما يصبح مستويًا، ويمكنك ضبط الصفر على وضع الهاتف الحالي.
• المسطرة: بالسنتيمتر أو الإنش على حافة الشاشة، مع ضبط دقتها ببطاقة بنكية (8.56 سم).
• البوصلة: الدرجة واسم الاتجاه (شمال، شمال شرق…) مع تعويض ميلان الهاتف.
• الكشاف: شغّل فلاش الهاتف بضغطة، أو استعمل ضوء الشاشة الأبيض إن لم يكن في هاتفك فلاش.
• يتذكر آخر أداة فتحتها.
• يعمل بلا إنترنت، والوضع الليلي متاح.

القراءات تقريبية وتعتمد على حساسات هاتفك. للأعمال الدقيقة استعمل أدوات القياس الحقيقية.

---

Toolbox brings four everyday tools together in one light app.

• Spirit level: lay the phone flat to see the bubble and the tilt on both axes in degrees, or stand it on its edge to measure one angle. A light vibration tells you when it is level, and you can set zero to the current position.
• Ruler: centimetres or inches along the screen edge, with calibration using a bank card (8.56 cm).
• Compass: heading in degrees and the direction name, with tilt compensation.
• Flashlight: turn on the phone's flash in one tap, or use a white screen light if your phone has no flash.
• Remembers the last tool you used.
• Works offline, with dark mode.

Readings are approximate and depend on your phone's sensors. For precise work, use real measuring tools.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## محول الوحدات · `com.bilalapps.units`

- Store title (ar): **محول الوحدات** (12/30) · (en): **Unit Converter** (14/30)
- Category: **Tools** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/unit_converter.html
- Graphics: `store/assets/unit_converter/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..05.jpg`
- Financial features declaration: My app does not provide financial features
- Permissions shown on Play: internet only
- Reviewer notes: Simple offline unit converter. No permissions beyond internet for ads, no account.

**Short description (ar)** (79/80): حوّل الطول والوزن والمساحة والحجم والحرارة والسرعة، مع الدونم والفدان والقيراط.

**Short description (en)** (73/80): Convert length, weight, area, volume, temperature and speed, incl. dunam.

<details><summary>Full description (ar / en)</summary>

محول الوحدات يحوّل أي قيمة في ثانية، ويعمل بلا إنترنت.

• ست فئات: الطول والوزن والمساحة والحجم والحرارة والسرعة.
• وحدات الأرض العربية: الدونم (1000 م²) والدونم العراقي (2500 م²) والفدان والقيراط المصريين، بجانب الهكتار والمتر المربع والإيكر.
• وحدات يومية: المليمتر والقدم والإنش والميل، والغرام والرطل والأونصة وقيراط الذهب، واللتر والغالون والكوب والملعقة، والعقدة والميل في الساعة.
• النتيجة كبيرة وواضحة، مع القيمة نفسها في كل وحدات الفئة دفعة واحدة.
• اعكس الوحدتين بضغطة، وانسخ النتيجة.
• المفضلة: احفظ التحويلات التي تستعملها كثيرًا وارجع إليها بضغطة.
• يتذكر آخر فئة ووحدات استعملتها.
• الوضع الليلي.

---

Unit Converter converts any value in a second, and works offline.

• Six categories: length, weight, area, volume, temperature and speed.
• Arab land units: dunam (1000 m²), Iraqi dunam (2500 m²), and the Egyptian feddan and qirat, alongside hectare, square metre and acre.
• Everyday units: millimetre, foot, inch and mile; gram, pound, ounce and gold carat; litre, gallon, cup and spoon; knot and mph.
• A large, clear result, plus the same value in every unit of the category at once.
• Swap units in one tap and copy the result.
• Favourites: save the conversions you use most and open them in one tap.
• Remembers your last category and units.
• Dark mode.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.

## حاسبة الضريبة: القيمة المضافة · `com.bilalapps.vat`

- Store title (ar): **حاسبة الضريبة: القيمة المضافة** (29/30) · (en): **VAT Calculator: Add & Remove** (28/30)
- Category: **Finance** · Target age: **18 and over** · Appeals to children: No
- Privacy policy: https://sebranialhachmi.github.io/privacy/vat_calc.html
- Graphics: `store/assets/vat_calc/icon-512.png`, `feature-1024x500.jpg`, phone screenshots `phone-01..04.jpg`
- Financial features declaration: Calculator only
- Permissions shown on Play: internet only
- Reviewer notes: Offline VAT calculator. No account and no data leaves the device. Not affiliated with any government or tax authority; results are labelled as estimates.

**Short description (ar)** (77/80): أضف ضريبة القيمة المضافة أو استخرجها من السعر في ثانية، مع فاتورة بعدة أصناف.

**Short description (en)** (78/80): Add VAT to a price or extract it in a second, plus a quick multi-item invoice.

<details><summary>Full description (ar / en)</summary>

حاسبة الضريبة تحسب لك ضريبة القيمة المضافة بسرعة ووضوح.

• إضافة الضريبة: اكتب المبلغ قبل الضريبة فيظهر مبلغ الضريبة والإجمالي مباشرة.
• استخراج الضريبة: من المبلغ الشامل، اعرف قيمة الضريبة والمبلغ الأصلي.
• نسب جاهزة للدول العربية (السعودية 15%، الإمارات وعُمان 5%، البحرين 10%، مصر 14%، الأردن 16%، الجزائر وتونس 19%، المغرب 20%، لبنان 11%، موريتانيا 16%)، أو اكتب أي نسبة أخرى.
• فاتورة بعدة أصناف: أضف الأصناف بالسعر والكمية، وحدد لكل صنف إن كان سعره شاملًا للضريبة أو قبلها، وأضف خصمًا قبل الضريبة، فيظهر المجموع قبل الضريبة والضريبة والإجمالي.
• انسخ النتيجة أو شاركها، أو شارك الفاتورة كاملة.
• آخر الحسابات محفوظة أمامك، ويمكنك مسحها.
• يقبل الأرقام العربية والإنجليزية، والوضع الليلي متاح.

التطبيق غير تابع لأي جهة حكومية أو ضريبية. النتائج تقديرية للاسترشاد، وتحقق دائمًا من فاتورتك الرسمية.

---

VAT Calculator works out value added tax quickly and clearly.

• Add VAT: enter the amount before VAT and see the VAT and the total at once.
• Extract VAT: from a VAT-inclusive amount, see the VAT and the original amount.
• Ready rates for Arab countries (Saudi Arabia 15%, UAE and Oman 5%, Bahrain 10%, Egypt 14%, Jordan 16%, Algeria and Tunisia 19%, Morocco 20%, Lebanon 11%, Mauritania 16%), or type any other rate.
• Multi-item invoice: add items with price and quantity, mark each price as VAT-inclusive or not, add a discount before VAT, and see the subtotal, VAT and total.
• Copy or share the result, or share the whole invoice.
• Your recent calculations are kept on screen and can be cleared.
• Accepts Arabic and English digits. Dark mode included.

This app is not affiliated with any government or tax authority. Results are estimates for guidance; always check your official invoice.

</details>

**Data safety**

| Data type | Collected / shared | Purposes | Required? |
|---|---|---|---|
| Location → Approximate location | Collected, shared (Google AdMob, from IP) | Advertising or marketing, Fraud prevention | Required |
| App activity → App interactions | Collected, shared (Google AdMob) | Advertising or marketing, Analytics | Required |
| App info and performance → Crash logs, Diagnostics | Collected, shared (Google AdMob) | Analytics, Fraud prevention | Required |
| Device or other IDs → Device or other IDs (advertising ID) | Collected, shared (Google AdMob) | Advertising or marketing, Analytics, Fraud prevention | Required |

- Data encrypted in transit: **Yes**
- Users can request deletion: **No** (no data is collected by us; Google ad data follows Google settings)
- Nothing else leaves the device.
