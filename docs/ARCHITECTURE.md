# معمارية قُرْب

- Flutter + Riverpod للعميل والمندوب.
- Next.js App Router + TypeScript للتاجر والإدارة.
- NestJS Modular Monolith: REST + Socket.IO.
- PostgreSQL، Redis، FCM، S3-compatible storage.
- OpenStreetMap مع مزود tiles/geocoding قابل للاستبدال؛ لا تعتمد على public Nominatim للإنتاج كثيف الاستخدام.

## وحدات الخادم
Auth، Users/RBAC، Addresses/Zones، Catalog، Cart، Orders، Payments، Dispatch، Tracking، Notifications، Admin، Audit.

## قواعد معمارية
الخادم مصدر الحقيقة للأسعار والرسوم. إنشاء الطلب داخل transaction مع idempotency. لا يرسل الطلب للمتجر قبل تحقق الدفع. webhook موقّع ومتحقق من المبلغ والعملة والمرجع ويمنع replay. Socket للتحديثات الحية، وREST لاستعادة الحالة بعد reconnect. الموقع لا يظهر إلا لصاحب الطلب النشط والمخولين. حالات الطلب منفصلة عن حالات الدفع.

## حالات الطلب
pending_payment → paid → store_accepted → preparing → ready_for_pickup → picked_up → on_the_way → delivered. حالات بديلة: payment_failed, store_rejected, cancelled, delivery_failed, refund_pending, refunded.

## التشغيل
Docker Compose للتطوير. لا تنشأ موارد إنتاجية أو فوترة قبل موافقة صريحة ومراجعة التكلفة والنسخ الاحتياطي وتوفر الخدمة في اليمن.
