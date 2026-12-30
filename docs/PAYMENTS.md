# الدفع المسبق — محافظ اليمن

## الحالة
لا توجد في المستودع حالياً وثائق API تجارية أو sandbox أو بيانات اعتماد أو تأكيد تعاقدي. لذلك لا يوجد تكامل دفع حي.

## المطلوب من كل مزود (جيب/Jeeb، جوالي/Jawali، أو غيرهما)
وثائق merchant API الرسمية؛ sandbox؛ إنشاء payment intent أو QR؛ تأكيد server-to-server؛ توقيع webhook؛ idempotency؛ استعلام الحالة؛ refund/reversal؛ التسوية والرسوم والحدود؛ KYC/KYB والتغطية التشغيلية في إب؛ تأكيد الجهة التنظيمية المختصة.

## Payment adapter contract
createPaymentIntent(order, amount, currency, idempotencyKey)
verifyWebhook(headers, rawBody)
getPaymentStatus(providerReference)
requestRefund(paymentReference, amount, reason)

لا يُخزن PIN أو OTP المحفظة. لا يعتمد redirect أو screenshot كإثبات. لا تصبح الدفعة paid إلا بعد تحقق مستقل من المزود ومطابقة المبلغ والعملة والطلب والمرجع. callbacks موقعة وidempotent ومحمية من replay. أي اختلاف يذهب إلى manual_review.

Mock provider للاختبارات المحلية فقط، معطل افتراضياً ولا يعرض لمستخدم حقيقي. لا تحفظ الأسرار في Git.
