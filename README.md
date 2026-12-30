# قُرْب | Qurb

**كل اللي تحتاجه… قريب منك**

منصة توصيل محلية تبدأ من مدينة إب، اليمن. هذا مستودع مستقل يجمع تطبيق العميل والمندوب ولوحات التاجر والإدارة وواجهة الخادم.

## حالة المشروع
مرحلة التأسيس: PRD، المعمارية، مخطط PostgreSQL، وهيكل API أولي. لم يُعلن عن جاهزية تشغيل إنتاجي بعد.
- سوق الإطلاق: حي واحد في مدينة إب، وتُحدد حدوده ميدانياً.
- الدفع: مسبق عبر المحافظ اليمنية بعد اعتماد التكامل والتحقق server-to-server.
- لا أسرار أو مفاتيح حقيقية في GitHub.

## البنية
- `apps/api`: NestJS API.
- `apps/customer`: Flutter للعميل (مرحلة قادمة).
- `apps/driver`: Flutter للمندوب (مرحلة قادمة).
- `apps/merchant-web`: Next.js للتاجر (مرحلة قادمة).
- `apps/admin-web`: Next.js للإدارة (مرحلة قادمة).
- `database`: PostgreSQL schema/migrations.
- `docs`: PRD والمعمارية وخطة التنفيذ والدفع.

## تشغيل API محلياً
1. انسخ `apps/api/.env.example` إلى `apps/api/.env` وعدّل القيم المحلية.
2. شغّل `docker compose up -d postgres redis`.
3. استخدم Node.js 22 ثم `npm install`.
4. شغّل `npm run api:dev`.
5. افحص `GET http://localhost:3000/api/v1/health` وSwagger على `/api/docs`.

## قواعد لا نتنازل عنها
- العربية وRTL افتراضياً.
- الخادم هو مصدر الحقيقة للأسعار والرسوم والإجماليات.
- لا يُرسل الطلب للمتجر قبل تأكيد الدفع من المزود.
- لا تُقبل صورة إيصال أو redirect كدليل دفع.
- معاملات الدفع idempotent وتتحقق من المبلغ والعملة والمرجع.
- Modular Monolith مناسب لـ MVP.
- لا فوترة أو نشر مدفوع دون موافقة صريحة.

راجع [PRD](docs/PRD.md)، [المعمارية](docs/ARCHITECTURE.md)، [خطة التنفيذ](docs/ROADMAP.md)، [الدفع](docs/PAYMENTS.md).
