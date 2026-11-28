// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'تطبيق المصادقة';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get signup => 'إنشاء حساب';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get loginButton => 'دخول';

  @override
  String get signupButton => 'التسجيل';

  @override
  String get noAccount => 'ليس لديك حساب؟';

  @override
  String get alreadyAccount => 'لديك حساب بالفعل؟';

  @override
  String get contactsTitle => 'دليل جهات الاتصال';

  @override
  String get searchContact => 'بحث عن جهة اتصال...';

  @override
  String contactCount(int count) {
    return 'عدد جهات الاتصال: $count';
  }

  @override
  String get noContact => 'لم يتم العثور على جهات اتصال';

  @override
  String get addContact => 'إضافة جهة اتصال';

  @override
  String get editContact => 'تعديل جهة الاتصال';

  @override
  String get deleteContact => 'حذف جهة الاتصال';

  @override
  String get contactDetails => 'تفاصيل جهة الاتصال';

  @override
  String get lastName => 'اللقب';

  @override
  String get firstName => 'الاسم';

  @override
  String get phone => 'رقم الهاتف';

  @override
  String get save => 'حفظ';

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get refresh => 'تحديث';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get requiredField => 'حقل إجباري';

  @override
  String get invalidPhone => 'رقم هاتف غير صالح';

  @override
  String get invalidEmail => 'بريد إلكتروني غير صالح';

  @override
  String get contactAdded => 'تمت إضافة جهة الاتصال بنجاح';

  @override
  String get contactUpdated => 'تم تعديل جهة الاتصال بنجاح';

  @override
  String get contactDeleted => 'تم حذف جهة الاتصال';

  @override
  String deleteConfirmation(String name) {
    return 'هل تريد حذف $name؟';
  }

  @override
  String get serverError => 'خطأ في الخادم';

  @override
  String get serverUnavailable => 'الخادم غير متاح';

  @override
  String get timeout => 'انتهت مهلة الاستجابة';

  @override
  String get language => 'اللغة';

  @override
  String get french => 'الفرنسية';

  @override
  String get arabic => 'العربية';

  @override
  String get error => 'خطأ';

  @override
  String get ok => 'موافق';

  @override
  String get or => 'أو';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get fillAllFields => 'يرجى ملء جميع الحقول';

  @override
  String get invalidCredentials => 'البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get back => 'رجوع';

  @override
  String get passwordTooShort =>
      'يجب أن تحتوي كلمة المرور على 6 أحرف على الأقل';

  @override
  String get passwordMismatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get emailAlreadyUsed => 'هذا البريد الإلكتروني مستخدم بالفعل';

  @override
  String get signupSuccess => 'تم التسجيل بنجاح';

  @override
  String welcomeUser(String name) {
    return 'مرحباً $name ! تم إنشاء حسابك بنجاح.';
  }

  @override
  String get alreadyAccountLogin => 'لديك حساب بالفعل؟ تسجيل الدخول';
}
