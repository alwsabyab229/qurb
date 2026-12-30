# قُرْب | Qurb

**كل اللي تحتاجه… قريب منك**

منصة توصيل محلية تبدأ من مدينة إب، اليمن. يجمع المستودع تطبيق العميل والمندوب ولوحات التاجر والإدارة وواجهة الخادم.

## الحالة الحالية
- [x] هيكل monorepo وتطبيقات Flutter وNext.js الأولية.
- [x] NestJS API مع فحص صحة الخدمة.
- [x] اتصال PostgreSQL عبر pool وإعدادات SSL اختيارية.
- [x] فحص جاهزية قاعدة البيانات: `GET /api/v1/health/readiness`.
- [x] ترحيلات PostgreSQL مرقمة وقابلة لإعادة التشغيل دون تكرار.
- [x] واجهات قراءة الكتالوج: التصنيفات والمتاجر والمنتجات.
- [ ] OTP إنتاجي، JWT/RBAC، دورة الطلب الكاملة، ربط المحافظ، التتبع والإشعارات.
- [ ] نشر خدمة API وقاعدة بيانات فعلية واختبار أجهزة Android.

**لا تعتبر المنصة جاهزة للإطلاق التجاري حتى تكتمل عناصر الإنتاج أعلاه وتُختبر.**

## بنية المشروع
- `apps/api`: NestJS API.
- `apps/customer`: Flutter للعميل.
- `apps/driver`: Flutter للمندوب.
- `apps/merchant-web`: Next.js للتاجر.
- `apps/admin-web`: Next.js للإدارة.
- `apps/api/migrations`: ترحيلات قاعدة البيانات.
- `database/schema.sql`: مرجع مخطط PostgreSQL.
- `docs`: المتطلبات والمعمارية وخطة التنفيذ والدفع.

## تشغيل API محلياً
1. انسخ `apps/api/.env.example` إلى `apps/api/.env` واضبط `DATABASE_URL`.
2. شغّل PostgreSQL محلياً: `docker compose up -d postgres`.
3. استخدم Node.js 22 ثم نفّذ `npm install`.
4. نفّذ ترحيلات القاعدة: `npm run db:migrate --workspace @qurb/api`.
5. شغّل الخادم: `npm run api:dev`.
6. افحص `GET /api/v1/health` و`GET /api/v1/health/readiness`.
7. وثائق Swagger: `/api/docs`.

## واجهات الكتالوج
- `GET /api/v1/catalog/categories`
- `GET /api/v1/catalog/stores`
- `GET /api/v1/catalog/branches/:branchId/products`

تتطلب واجهات الكتالوج قاعدة بيانات مهيأة، وتعرض فقط الفروع والمتاجر النشطة والمفتوحة والواقعة في منطقة توصيل مفعلة. لا تُنشئ الترحيلات متجراً أو منطقة توصيل نشطة تلقائياً.

## قواعد تشغيل وأمان
- العربية وRTL افتراضياً.
- الخادم مصدر الحقيقة للأسعار والرسوم والإجماليات.
- لا يُرسل الطلب للمتجر قبل التحقق server-to-server من الدفع.
- لا تُقبل صورة إيصال أو redirect كدليل دفع.
- معاملات الدفع يجب أن تكون idempotent وتتحقق من المبلغ والعملة والمرجع.
- لا تُخزّن أرقام PIN أو OTP الخاصة بالمحافظ.
- لا أسرار أو مفاتيح حقيقية في GitHub.
- لا تفعيل دفع حي أو خدمات مدفوعة قبل اعتماد المزود وموافقة مالك المشروع.

راجع [PRD](docs/PRD.md)، [المعمارية](docs/ARCHITECTURE.md)، [خطة التنفيذ](docs/ROADMAP.md)، [الدفع](docs/PAYMENTS.md).
