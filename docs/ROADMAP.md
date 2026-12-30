# خارطة التنفيذ واختبارات القبول

1. التأسيس: ملفات المشروع، Docker، CI، مخطط البيانات.
2. API: NestJS، config، validation، Swagger، health/readiness. قبول: health 200 وreadiness يكشف تعطل DB.
3. Auth: OTP provider abstraction، JWT، refresh rotation، RBAC، rate limits. قبول: منع تجاوز الدور وتحديد معدل OTP.
4. Catalog/Zones: CRUD ومتاجر وفروع ومنتجات ومناطق ورسوم. قبول: رفض عنوان خارج المنطقة ومنتج غير متاح.
5. Cart/Orders/Payments: إعادة تسعير server-side، order transaction، payment adapter. قبول: idempotency ورفض webhook المزور والمبلغ المتلاعب به والدفع المكرر.
6. Merchant/Dispatch: قبول/رفض وإسناد ذري. قبول: لا يقبل مندوبان المهمة نفسها.
7. Flutter: العميل ثم المندوب مع widget/integration tests.
8. Next.js: لوحة التاجر والإدارة مع RTL وRBAC وaudit.
9. الإطلاق: اختبارات E2E وأمن ونسخ احتياطي وتجربة حي واحد ستة أسابيع.

لا يُعلن اكتمال MVP قبل OTP إنتاجي، ومحفظة بعقد ووثائق واختبار دفع/استرداد/مصالحة، وسياسة خصوصية، ودعم وتشغيل واختبارات ناجحة.
