# Rijal Al-Fajar Pro — Supabase Android Starter

یہ Flutter + Supabase کا ابتدائی Android starter ہے، مکمل production app نہیں۔

## موجودہ خصوصیات
- Supabase email/password signup اور login
- پانچ نمازوں کے لیے camera-only تصویر submission
- Private Storage bucket میں تصویر upload
- prayer_submissions میں pending ریکارڈ

## APK build کرنے کے لیے
1. Supabase Project Settings میں Project URL اور Publishable key حاصل کریں۔
2. GitHub repository Settings > Secrets and variables > Actions میں دو secrets بنائیں:
   - SUPABASE_URL
   - SUPABASE_ANON_KEY (Supabase کی sb_publishable_... key)
3. Actions tab > Build Android APK > Run workflow منتخب کریں۔
4. مکمل ہونے پر workflow artifact rijal-al-fajar-pro-apk ڈاؤن لوڈ کریں اور اس میں app-release.apk ہوگا۔

## ضروری
- service_role یا sb_secret key کبھی mobile app یا GitHub secret میں استعمال نہ کریں۔
- SQL Editor میں schema.sql صرف اسی صورت چلائیں جب tables/policies پہلے سے نہ بنی ہوں؛ آپ کے موجودہ project میں SQL پہلے ہی کامیابی سے چل چکا ہے۔
- Admin review UI، 40-day server-side eligibility، reward payout اور push notifications ابھی شامل نہیں۔
- نماز کی تصویر نماز کی ادائیگی یا مسجد میں موجودگی کا قطعی ثبوت نہیں۔
- تصاویر حساس ذاتی ڈیٹا ہیں؛ private bucket اور محدود رسائی برقرار رکھیں۔
