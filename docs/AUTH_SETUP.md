# إعداد تسجيل الدخول في قُرْب

هذه المرحلة تضيف أساس المصادقة إلى API. لا تعني أن تسجيل الدخول أصبح جاهزاً للمستخدمين قبل إكمال الإعداد أدناه.

## طرق الدخول

- Google: يرسل التطبيق Google ID token إلى `POST /api/v1/auth/google`. يتحقق الخادم من التوقيع والجمهور والبريد الموثق ثم يصدر JWT.
- الهاتف عبر واتساب: ينشئ التطبيق تحدياً في `POST /api/v1/auth/whatsapp/challenge`. يرسل المستخدم الرمز بنفسه برسالة واتساب إلى رقم قُرْب المفعّل في WhatsApp Cloud API، ثم يستطلع التطبيق `POST /api/v1/auth/whatsapp/poll`. هذه آلية إثبات ملكية رقم برسالة واردة وليست OTP يرسله النشاط التجاري.

## متغيرات الخادم

أضف القيم التالية في إعدادات بيئة خادم API، ولا تضعها في Git أو تطبيق Flutter:

- `DATABASE_URL`: اتصال PostgreSQL.
- `JWT_ACCESS_SECRET`: قيمة عشوائية قوية لا تقل عن 32 بايت.
- `GOOGLE_CLIENT_ID`: OAuth 2.0 Web client ID المستخدم كجمهور للتحقق من ID token.
- `META_APP_SECRET`: App Secret الخاص بتطبيق Meta.
- `WHATSAPP_WEBHOOK_VERIFY_TOKEN`: قيمة سرية تختارها للتحقق الأولي من webhook.
- `WHATSAPP_PHONE_NUMBER_ID`: Phone Number ID من WhatsApp Cloud API.

## قاعدة البيانات

شغّل ترحيلات قاعدة البيانات بعد أخذ نسخة احتياطية:

```bash
npm run db:migrate --workspace @qurb/api
```

تضيف migration رقم 003 حقول Google وجدول تحديات واتساب. لا تُشغّلها على قاعدة الإنتاج قبل مراجعة النسخة الاحتياطية والاتصال الصحيح.

## Meta Webhook

- Callback URL: `https://YOUR_API_HOST/api/v1/webhooks/whatsapp`
- Verify token: نفس قيمة `WHATSAPP_WEBHOOK_VERIFY_TOKEN`.
- اشترك في حقل Webhook `messages`.
- يجب أن يكون الخادم متاحاً عبر HTTPS عام.
- يتحقق API من `X-Hub-Signature-256` باستخدام `META_APP_SECRET` قبل معالجة الرسائل.

## قيود الإطلاق

- لا يوجد إرسال SMS ولا Firebase Phone Auth.
- لا يوجد إرسال تلقائي لرسائل واتساب من النشاط التجاري في هذا المسار.
- لا تضع Meta App Secret أو JWT secret أو أي Access Token في Flutter أو المستودع.
- لا يتم قبول رقم واتساب كموثق إلا بعد وصول الرسالة من نفس رقم الهاتف وتطابق رمز صالح غير منتهي وغير مستهلك.
- قبل الإطلاق يلزم إضافة تحديد معدل على مستوى IP، ومراجعة إعدادات CORS وHTTPS، واختبارات تكامل على رقم واتساب معتمد.
- لا يتم تفعيل المدفوعات الحية أو أي فوترة في هذه المرحلة.
