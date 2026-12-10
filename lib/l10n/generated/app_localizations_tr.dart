// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Kolay Muhasebe';

  @override
  String get addEntry => 'Kayıt Ekle';

  @override
  String get editEntry => 'Kaydı Düzenle';

  @override
  String get seeMore => 'Daha fazla';

  @override
  String get noDescription => 'Açıklama yok';

  @override
  String get amountTextFieldHint => 'Tutar';

  @override
  String get descriptionTextFieldHint => 'Açıklama (isteğe bağlı)';

  @override
  String get allEntries => 'Tüm Kayıtlar';

  @override
  String get categoryDropdownHint => 'Kategori (isteğe bağlı)';

  @override
  String get categoryLabel => 'Kategori';

  @override
  String get categoryFoodAndDrinks => 'Yiyecek & İçecek';

  @override
  String get categoryShopping => 'Alışveriş';

  @override
  String get categoryTransport => 'Ulaşım';

  @override
  String get categoryHome => 'Ev';

  @override
  String get categoryEntertainment => 'Eğlence';

  @override
  String get categoryHealth => 'Sağlık';

  @override
  String get categoryOther => 'Diğer';

  @override
  String get exportEntries => 'Dışa Aktar';

  @override
  String get exportFormatTitle => 'Kayıtları Dışa Aktar';

  @override
  String get exportPdfTitle => 'PDF olarak dışa aktar';

  @override
  String get exportPdfSubtitle => 'Özet ve düzenli işlem tablosu';

  @override
  String get exportCsvTitle => 'CSV olarak dışa aktar';

  @override
  String get exportCsvSubtitle => 'Excel veya Numbers için tablo dosyası';

  @override
  String get exportingEntries => 'Dışa aktarılıyor...';

  @override
  String get exportEntriesError => 'Dışa aktarılırken bir hata oluştu.';

  @override
  String get deleteEntry => 'Sil';

  @override
  String get cancel => 'İptal';

  @override
  String get done => 'Tamam';

  @override
  String get tryAgain => 'Tekrar Dene';

  @override
  String get recordAgain => 'Tekrar Kaydet';

  @override
  String get saveEntry => 'Kaydet';

  @override
  String get saveChanges => 'Değişiklikleri Kaydet';

  @override
  String get saveReceipt => 'Fişi Kaydet';

  @override
  String get savingLabel => 'Kaydediliyor...';

  @override
  String get invalidAmountError => 'Lütfen geçerli bir tutar girin.';

  @override
  String get deleteEntryDialogTitle => 'Kaydı Sil';

  @override
  String get deleteEntryDialogContent =>
      'Bu kaydı silmek istediğinden emin misin?';

  @override
  String get home_bottom_navigation_label => 'Ana Sayfa';

  @override
  String get reports_bottom_navigation_label => 'Raporlar';

  @override
  String get about_bottom_navigation_label => 'Hakkında';

  @override
  String get settingsNavLabel => 'Ayarlar';

  @override
  String get netBalance => 'Net Bakiye';

  @override
  String get incomeLabel => 'Gelir';

  @override
  String get expensesLabel => 'Gider';

  @override
  String get expenseLabel => 'Gider';

  @override
  String get todayLabel => 'Bugün';

  @override
  String get yesterdayLabel => 'Dün';

  @override
  String get dateLabel => 'Tarih';

  @override
  String get noEntriesThisMonth => 'Bu ay henüz kayıt yok';

  @override
  String get noEntriesShort => 'Kayıt yok';

  @override
  String get noEntriesThisMonthHint =>
      'Saniyeler içinde gider veya gelir eklemek için Ses, Tara veya Ekle düğmesine dokun.';

  @override
  String get voiceAction => 'Ses';

  @override
  String get scanAction => 'Tara';

  @override
  String get addAction => 'Ekle';

  @override
  String get voiceToEntryTitle => 'Sesle Kayıt';

  @override
  String get voiceHintExample =>
      'Örnek: \"Öğle yemeği 350 lira ve kahve 120 lira\"';

  @override
  String get voiceAnalyzing => 'Ses çözümleniyor ve kayıtlar çıkarılıyor...';

  @override
  String get voicePermissionRequired =>
      'Sesli kayıt için mikrofon izni gereklidir.';

  @override
  String get voiceParseError => 'Kayıt anlaşılamadı. Lütfen tekrar deneyin.';

  @override
  String get voiceRecordingStartError => 'Mikrofon kaydı başlatılamadı.';

  @override
  String get voiceNoAmountsDetected =>
      'Tutar algılanamadı. Örnek: \"Öğle yemeği 250 lira\" demeyi deneyin.';

  @override
  String get reviewVoiceEntrySingle => 'Sesli Kaydı İncele';

  @override
  String reviewVoiceEntriesCount(int count) {
    return '$count Sesli Kaydı İncele';
  }

  @override
  String saveAllCount(int count) {
    return 'Tümünü Kaydet ($count)';
  }

  @override
  String get noEntriesToSave => 'Kaydedilecek öğe yok.';

  @override
  String get savedVoiceEntrySingle => '1 sesli kayıt kaydedildi.';

  @override
  String savedVoiceEntriesCount(int count) {
    return '$count sesli kayıt kaydedildi.';
  }

  @override
  String freeAiRemaining(int count) {
    return '$count ücretsiz hak';
  }

  @override
  String get scanReceiptTitle => 'Fiş Tara';

  @override
  String get scanReceiptSubtitle =>
      'Net bir fotoğraf çekin veya galeriden seçin.';

  @override
  String get galleryLabel => 'Galeri';

  @override
  String get cameraLabel => 'Kamera';

  @override
  String get analyzingReceipt => 'Fiş analiz ediliyor...';

  @override
  String get receiptAnalyzeFailed =>
      'Fiş net okunamadı. Lütfen daha aydınlık bir fotoğraf deneyin.';

  @override
  String get receiptScanError => 'Fiş taranamadı. Lütfen tekrar deneyin.';

  @override
  String get confirmReceiptTitle => 'Fişi Onayla';

  @override
  String get totalAmountLabel => 'Toplam Tutar';

  @override
  String get merchantLabel => 'İşletme';

  @override
  String lineItemsCount(int count) {
    return 'Kalemler ($count)';
  }

  @override
  String get preferencesSection => 'Tercihler';

  @override
  String get currencyLabel => 'Para Birimi';

  @override
  String get selectCurrencyTitle => 'Para Birimi Seç';

  @override
  String get currencyAutoLabel => 'Otomatik (Cihaz Dili)';

  @override
  String get appearanceLabel => 'Görünüm';

  @override
  String get themeSystem => 'Sistem varsayılanı';

  @override
  String get themeLight => 'Açık';

  @override
  String get themeDark => 'Koyu';

  @override
  String get accountAndPlusSection => 'Hesap ve Plus';

  @override
  String get plusTitle => 'Super Simple Plus';

  @override
  String get plusActiveSubtitle =>
      'Aktif — Sınırsız Ses, Fiş ve Bulut Eşitleme';

  @override
  String get plusInactiveSubtitle =>
      'Sınırsız ses, fiş tarama ve eşitlemeyi açın';

  @override
  String get cloudSyncAccountTitle => 'Bulut Eşitleme Hesabı';

  @override
  String get cloudSyncSignedIn => 'Giriş yapıldı';

  @override
  String get cloudSyncOptionalSubtitle =>
      'İsteğe bağlı — Çoklu cihaz yedeği için giriş yapın';

  @override
  String get signOutLabel => 'Çıkış yap';

  @override
  String get incomeVsExpensesTitle => 'Gelir ve Giderler';

  @override
  String get categoryBreakdownTitle => 'Kategoriye Göre Harcama';

  @override
  String get noExpensesToBreakDown =>
      'Kategori dağılımı için henüz gider kaydı yok.';

  @override
  String get day_of_week_monday => 'Pzt';

  @override
  String get day_of_week_tuesday => 'Sal';

  @override
  String get day_of_week_wednesday => 'Çar';

  @override
  String get day_of_week_thursday => 'Per';

  @override
  String get day_of_week_friday => 'Cum';

  @override
  String get day_of_week_saturday => 'Cmt';

  @override
  String get day_of_week_sunday => 'Paz';

  @override
  String get reports_bottom_label_january => 'Oca';

  @override
  String get reports_bottom_label_february => 'Şub';

  @override
  String get reports_bottom_label_march => 'Mar';

  @override
  String get reports_bottom_label_april => 'Nis';

  @override
  String get reports_bottom_label_may => 'May';

  @override
  String get reports_bottom_label_june => 'Haz';

  @override
  String get reports_bottom_label_july => 'Tem';

  @override
  String get reports_bottom_label_august => 'Ağu';

  @override
  String get reports_bottom_label_september => 'Eyl';

  @override
  String get reports_bottom_label_october => 'Eki';

  @override
  String get reports_bottom_label_november => 'Kas';

  @override
  String get reports_bottom_label_december => 'Ara';

  @override
  String get reports_bottom_label_week => 'Hafta';

  @override
  String get reports_screen_title => 'Raporlar';

  @override
  String get reports_screen_grouping_daily => 'Günlük';

  @override
  String get reports_screen_grouping_weekly => 'Haftalık';

  @override
  String get reports_screen_grouping_monthly => 'Aylık';

  @override
  String get about_screen_title => 'Hakkında';

  @override
  String get no_entries_found =>
      'Kayıt bulunamadı.\nİlk kaydını eklemeye hazır mısın?';

  @override
  String get app_name => 'Kolay Muhasebe';

  @override
  String get social_media_title => 'Sosyal Medyada Bizi Takip Et!';

  @override
  String get twitter_title => 'Twitter';

  @override
  String get twitter_handle => '@AccountantApp';

  @override
  String get instagram_title => 'Instagram';

  @override
  String get instagram_handle => '@supersimpleaccountant';

  @override
  String get contact_title => 'İletişim';

  @override
  String get contact_subtitle => 'Bize e-posta gönder';

  @override
  String get attributions_title => 'Atıflar';

  @override
  String get attributions_subtitle =>
      'Kullandığımız ikonlar ve illüstrasyonlar';

  @override
  String get copyright_text => '© 2026 Kolay Muhasebe\nTüm hakları saklıdır.';

  @override
  String get onboardingSkip => 'Atla';

  @override
  String get onboardingNext => 'Devam Et';

  @override
  String get onboardingVoiceTitle => 'Ne harcadığını söyle yeter.';

  @override
  String get onboardingVoiceSubtitle =>
      'Tek konuşmayla bir veya birden fazla harcama ekle.';

  @override
  String get onboardingReceiptTitle => 'Fişini çek, anında işlensin.';

  @override
  String get onboardingReceiptSubtitle =>
      'Otomatik tutar, akıllı kategori ve net aylık raporlar.';

  @override
  String get onboardingHeroTitle => 'Sadece konuş.\nBütçen anında işlensin.';

  @override
  String get onboardingHeroSubtitle =>
      'Harcadıklarını doğalca söyle — tutar, kategori ve tarih saniyeler içinde kaydedilsin.';

  @override
  String get onboardingVoiceSampleQuote =>
      '\"Öğle yemeği 245 lira ve kahve 95 lira\"';

  @override
  String get onboardingVoiceSampleMeta =>
      'Otomatik 2 kayda ayrıldı • Tüm diller';

  @override
  String get voiceSwitchMethodLabel => 'Veya yöntem değiştir';

  @override
  String get captureOptionsTitle => 'Kayıt Ekle';

  @override
  String get onboardingFeatureVoiceTitle => 'Sesle Kayıt';

  @override
  String get onboardingFeatureVoiceSubtitle =>
      'Tek konuşmayla bir veya birden fazla işlem ekle.';

  @override
  String get onboardingFeatureReceiptTitle => 'Fiş Tarayıcı';

  @override
  String get onboardingFeatureReceiptSubtitle =>
      'Fişi çek, tutar ve kategori anında dolsun.';

  @override
  String get onboardingFeatureManualTitle => '2 Saniyede Manuel Giriş';

  @override
  String get onboardingFeatureManualSubtitle =>
      'Hızlı, gizli ve çevrimdışı öncelikli takip.';

  @override
  String get onboardingCurrencyTitle => 'Para birimini seç';

  @override
  String get onboardingCurrencySubtitle =>
      'Cihazından otomatik algılarız veya aşağıdan seçebilirsin. Ayarlar\'dan her zaman değiştirebilirsin.';

  @override
  String get onboardingTrialTitle => 'Saniyeler içinde takibe başla.';

  @override
  String get onboardingTrialSubtitle =>
      'Sınırsız manuel takip hep ücretsiz. Hesap gerekmez.';

  @override
  String get onboardingTrialBullet1 =>
      'Sınırsız manuel kayıt ve aylık raporlar';

  @override
  String get onboardingTrialBullet2 => 'Sesle kayıt ve fiş tarama dahil';

  @override
  String get onboardingTrialBullet3 =>
      'Hesap gerekmez — verilerin cihazında güvende';

  @override
  String get onboardingStartFree => 'Ücretsiz Başla';

  @override
  String get onboardingExplorePlus => 'Super Simple Plus\'ı İncele';

  @override
  String plusFreeQuotaSubtitle(int remaining, int limit) {
    return '$limit ücretsiz ses ve fiş kaydından $remaining kaldı';
  }

  @override
  String get manualEntryAction => 'Manuel Giriş';

  @override
  String savedToMonthMessage(String month) {
    return '$month ayına kaydedildi';
  }

  @override
  String get viewAction => 'Görüntüle';
}
