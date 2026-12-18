import 'package:flutter/widgets.dart';
import '../data/store.dart';
import 'format.dart';

class S {
  S(this.l);
  final String l;
  static S of(BuildContext c) => S(StoreScope.of(c).lang);

  String t(String k) => (_m[l] ?? _m['en']!)[k] ?? _m['en']![k] ?? k;

  String month(String key) {
    final p = key.split('-');
    final y = p[0];
    final i = (int.tryParse(p[1]) ?? 1) - 1;
    return '${_months[l]![i.clamp(0, 11)]} $y';
  }

  static Map<String, Map<String, String>> get all => _m;

  static const _months = {
    'en': ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'],
    'fr': ['janvier', 'février', 'mars', 'avril', 'mai', 'juin', 'juillet', 'août', 'septembre', 'octobre', 'novembre', 'décembre'],
    'ar': ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'],
  };

  static final Map<String, Map<String, String>> _m = {
    'en': {
      'tagline': 'Plan every coin. Keep what is left.',
      'totalSpent': 'Total spent', 'savedToPool': 'Saved to savings pool',
      'curDZD': 'Algerian dinar', 'curUSD': 'US dollar', 'curEUR': 'Euro', 'curGBP': 'Pound sterling',
      'tabBudget': 'Budget', 'tabTargets': 'Targets', 'tabHistory': 'History', 'tabSettings': 'Settings',
      'actualLeft': 'Left to spend', 'startedWith': 'Started with', 'totalBudgeted': 'Budgeted', 'projectedLeft': 'Projected left',
      'overBudget': 'Your budgets are higher than your income.',
      'income': 'Income', 'addIncome': 'Add income', 'setStarting': 'Starting income', 'addExtra': 'Extra income',
      'amount': 'Amount', 'noteOptional': 'Note (optional)', 'save': 'Save', 'cancel': 'Cancel', 'delete': 'Delete', 'edit': 'Edit',
      'categories': 'Categories', 'newCategory': 'New category', 'editCategory': 'Edit category', 'catName': 'Category name', 'monthlyBudget': 'Monthly budget',
      'noCats': 'No categories yet', 'noCatsHint': 'Create envelopes like Food or Transport and give each a monthly budget.',
      'remaining': 'left', 'overBy': 'Over by', 'low': 'Running low', 'spent': 'Spent', 'subtract': 'Subtract', 'subtractFrom': 'Subtract from',
      'txns': 'Transactions', 'noTxns': 'No expenses yet this month.', 'undo': 'Undo', 'showMore': 'Show more',
      'pool': 'Savings pool', 'targets': 'Targets', 'newTarget': 'New target', 'editTarget': 'Edit target', 'targetName': 'Target name', 'targetAmount': 'Target amount',
      'funded': 'Funded', 'markPurchased': 'Mark as purchased', 'purchased': 'Purchased and deducted from savings',
      'noTargets': 'No targets yet', 'noTargetsHint': 'Add big goals and rank them. Your savings fill the first one, then spill into the next.',
      'deposit': 'Deposit', 'withdraw': 'Withdraw', 'adjustPool': 'Adjust savings pool', 'completed': 'Completed', 'dragHint': 'Hold the handle to reorder',
      'history': 'History', 'noHistory': 'No monthly cards yet', 'noHistoryHint': 'When you close a month, a card with your income, spending and savings appears here.',
      'closeMonth': 'Close month', 'closeTitle': 'Close this month?', 'closeBody': 'What is left moves to your savings pool and categories start a new month. This cannot be undone.',
      'newMonthBanner': 'A new month has started. Close the last one to save its card.', 'saved': 'Saved', 'breakdown': 'By category', 'addedToPool': 'Added to savings pool',
      'settings': 'Settings', 'language': 'Language', 'currency': 'Currency', 'currencyHint': 'Symbol or short code (up to 5 characters)',
      'theme': 'Appearance', 'themeSystem': 'System', 'themeLight': 'Light', 'themeDark': 'Dark',
      'legal': 'Terms and privacy', 'export': 'Export data', 'exported': 'Copied to clipboard',
      'resetAll': 'Delete all data', 'resetTitle': 'Delete everything?', 'resetBody': 'Income, categories, expenses, targets and history will be erased from this device for good.',
      'about': 'About', 'aboutBody': 'A budgeting app that works fully on your phone. Your data never leaves it.', 'version': 'Version',
      'errAmount': 'Enter a valid amount', 'errName': 'Enter a name (up to 24 characters)', 'errNotEnough': 'More than your savings pool',
      'confirmDeleteTitle': 'Delete this?', 'confirmDeleteBody': 'This cannot be undone.',
      'legalTitle': 'Terms of use and privacy',
      'legalBody': 'Draft, not legal advice.\n\nPrivacy\nBudgedz keeps everything on your device. There is no account, no server, no analytics and no ads. Nothing is sent to the developer or to anyone else.\nStored on your device: your income, categories, expenses, notes, savings targets and settings. Use Export data to copy it and Delete all data to erase it. Uninstalling the app also erases it.\n\nTerms\nBudgedz is a planning tool, not financial advice. Results are only as accurate as what you enter. The app is provided as is, without warranty, and the developer is not liable for decisions made with it. Governing law: Algeria.\n\nContact: $kContactEmail',
    },
    'fr': {
      'tagline': 'Planifiez chaque pièce. Gardez le reste.',
      'totalSpent': 'Total dépensé', 'savedToPool': 'Versé à l’épargne',
      'curDZD': 'Dinar algérien', 'curUSD': 'Dollar américain', 'curEUR': 'Euro', 'curGBP': 'Livre sterling',
      'tabBudget': 'Budget', 'tabTargets': 'Objectifs', 'tabHistory': 'Historique', 'tabSettings': 'Réglages',
      'actualLeft': 'Reste à dépenser', 'startedWith': 'Départ', 'totalBudgeted': 'Budgété', 'projectedLeft': 'Reste prévu',
      'overBudget': 'Vos budgets dépassent vos revenus.',
      'income': 'Revenu', 'addIncome': 'Ajouter un revenu', 'setStarting': 'Revenu de départ', 'addExtra': 'Revenu extra',
      'amount': 'Montant', 'noteOptional': 'Note (facultatif)', 'save': 'Enregistrer', 'cancel': 'Annuler', 'delete': 'Supprimer', 'edit': 'Modifier',
      'categories': 'Catégories', 'newCategory': 'Nouvelle catégorie', 'editCategory': 'Modifier la catégorie', 'catName': 'Nom de la catégorie', 'monthlyBudget': 'Budget mensuel',
      'noCats': 'Aucune catégorie', 'noCatsHint': 'Créez des enveloppes comme Repas ou Transport avec un budget mensuel.',
      'remaining': 'restant', 'overBy': 'Dépassé de', 'low': 'Bientôt épuisé', 'spent': 'Dépensé', 'subtract': 'Soustraire', 'subtractFrom': 'Soustraire de',
      'txns': 'Transactions', 'noTxns': 'Aucune dépense ce mois-ci.', 'undo': 'Annuler', 'showMore': 'Voir plus',
      'pool': 'Épargne', 'targets': 'Objectifs', 'newTarget': 'Nouvel objectif', 'editTarget': 'Modifier l’objectif', 'targetName': 'Nom de l’objectif', 'targetAmount': 'Montant visé',
      'funded': 'Financé', 'markPurchased': 'Marquer comme acheté', 'purchased': 'Acheté et déduit de l’épargne',
      'noTargets': 'Aucun objectif', 'noTargetsHint': 'Ajoutez vos grands projets et classez-les. L’épargne remplit le premier, puis déborde sur le suivant.',
      'deposit': 'Déposer', 'withdraw': 'Retirer', 'adjustPool': 'Ajuster l’épargne', 'completed': 'Terminés', 'dragHint': 'Maintenez la poignée pour réordonner',
      'history': 'Historique', 'noHistory': 'Aucune fiche mensuelle', 'noHistoryHint': 'Quand vous clôturez un mois, une fiche avec revenus, dépenses et épargne apparaît ici.',
      'closeMonth': 'Clôturer le mois', 'closeTitle': 'Clôturer ce mois ?', 'closeBody': 'Le reste va dans votre épargne et les catégories repartent pour un nouveau mois. Action irréversible.',
      'newMonthBanner': 'Un nouveau mois a commencé. Clôturez le précédent pour enregistrer sa fiche.', 'saved': 'Épargné', 'breakdown': 'Par catégorie', 'addedToPool': 'Ajouté à l’épargne',
      'settings': 'Réglages', 'language': 'Langue', 'currency': 'Devise', 'currencyHint': 'Symbole ou code court (5 caractères max)',
      'theme': 'Apparence', 'themeSystem': 'Système', 'themeLight': 'Clair', 'themeDark': 'Sombre',
      'legal': 'Conditions et confidentialité', 'export': 'Exporter les données', 'exported': 'Copié dans le presse-papiers',
      'resetAll': 'Supprimer toutes les données', 'resetTitle': 'Tout supprimer ?', 'resetBody': 'Revenus, catégories, dépenses, objectifs et historique seront effacés définitivement de cet appareil.',
      'about': 'À propos', 'aboutBody': 'Une application de budget qui fonctionne entièrement sur votre téléphone. Vos données n’en sortent jamais.', 'version': 'Version',
      'errAmount': 'Saisissez un montant valide', 'errName': 'Saisissez un nom (24 caractères max)', 'errNotEnough': 'Supérieur à votre épargne',
      'confirmDeleteTitle': 'Supprimer ?', 'confirmDeleteBody': 'Cette action est irréversible.',
      'legalTitle': 'Conditions d’utilisation et confidentialité',
      'legalBody': 'Projet, ne constitue pas un avis juridique.\n\nConfidentialité\nBudgedz garde tout sur votre appareil. Pas de compte, pas de serveur, pas d’analyse, pas de publicité. Rien n’est envoyé au développeur ni à un tiers.\nStocké sur votre appareil : revenus, catégories, dépenses, notes, objectifs d’épargne et réglages. « Exporter les données » les copie, « Supprimer toutes les données » les efface. Désinstaller l’application les efface aussi.\n\nConditions\nBudgedz est un outil de planification, pas un conseil financier. Les résultats dépendent de ce que vous saisissez. L’application est fournie telle quelle, sans garantie, et le développeur n’est pas responsable des décisions prises avec elle. Droit applicable : Algérie.\n\nContact : $kContactEmail',
    },
    'ar': {
      'tagline': 'خطّط لكل قطعة نقد. وادّخر ما تبقّى.',
      'totalSpent': 'إجمالي المصروف', 'savedToPool': 'أُضيف إلى المدخرات',
      'curDZD': 'دينار جزائري', 'curUSD': 'دولار أمريكي', 'curEUR': 'يورو', 'curGBP': 'جنيه إسترليني',
      'tabBudget': 'الميزانية', 'tabTargets': 'الأهداف', 'tabHistory': 'السجل', 'tabSettings': 'الإعدادات',
      'actualLeft': 'المتبقي للإنفاق', 'startedWith': 'بدأتَ بـ', 'totalBudgeted': 'المخصّص', 'projectedLeft': 'المتوقع بقاؤه',
      'overBudget': 'ميزانياتك أكبر من دخلك.',
      'income': 'الدخل', 'addIncome': 'إضافة دخل', 'setStarting': 'الدخل الابتدائي', 'addExtra': 'دخل إضافي',
      'amount': 'المبلغ', 'noteOptional': 'ملاحظة (اختياري)', 'save': 'حفظ', 'cancel': 'إلغاء', 'delete': 'حذف', 'edit': 'تعديل',
      'categories': 'الفئات', 'newCategory': 'فئة جديدة', 'editCategory': 'تعديل الفئة', 'catName': 'اسم الفئة', 'monthlyBudget': 'الميزانية الشهرية',
      'noCats': 'لا توجد فئات بعد', 'noCatsHint': 'أنشئ مظاريف مثل الطعام أو المواصلات وحدّد لكل منها ميزانية شهرية.',
      'remaining': 'متبقٍ', 'overBy': 'تجاوز بـ', 'low': 'على وشك النفاد', 'spent': 'المصروف', 'subtract': 'اخصم', 'subtractFrom': 'اخصم من',
      'txns': 'المعاملات', 'noTxns': 'لا مصروفات هذا الشهر بعد.', 'undo': 'تراجع', 'showMore': 'عرض المزيد',
      'pool': 'مجمّع المدخرات', 'targets': 'الأهداف', 'newTarget': 'هدف جديد', 'editTarget': 'تعديل الهدف', 'targetName': 'اسم الهدف', 'targetAmount': 'مبلغ الهدف',
      'funded': 'ممول', 'markPurchased': 'تم الشراء', 'purchased': 'تم الشراء وخُصم من المدخرات',
      'noTargets': 'لا أهداف بعد', 'noTargetsHint': 'أضف أهدافك الكبيرة ورتّبها. مدخراتك تملأ الأول ثم تنتقل إلى التالي.',
      'deposit': 'إيداع', 'withdraw': 'سحب', 'adjustPool': 'تعديل المدخرات', 'completed': 'المكتملة', 'dragHint': 'اضغط مطولًا على المقبض لإعادة الترتيب',
      'history': 'السجل', 'noHistory': 'لا توجد بطاقات شهرية', 'noHistoryHint': 'عند إغلاق الشهر تظهر هنا بطاقة تلخّص دخلك ومصروفك وما ادّخرته.',
      'closeMonth': 'إغلاق الشهر', 'closeTitle': 'إغلاق هذا الشهر؟', 'closeBody': 'ينتقل المتبقي إلى مجمّع المدخرات وتبدأ الفئات شهرًا جديدًا. لا يمكن التراجع.',
      'newMonthBanner': 'بدأ شهر جديد. أغلق الشهر السابق لحفظ بطاقته.', 'saved': 'المدّخر', 'breakdown': 'حسب الفئة', 'addedToPool': 'أُضيف إلى المدخرات',
      'settings': 'الإعدادات', 'language': 'اللغة', 'currency': 'العملة', 'currencyHint': 'رمز أو اختصار (حتى 5 أحرف)',
      'theme': 'المظهر', 'themeSystem': 'النظام', 'themeLight': 'فاتح', 'themeDark': 'داكن',
      'legal': 'الشروط والخصوصية', 'export': 'تصدير البيانات', 'exported': 'تم النسخ إلى الحافظة',
      'resetAll': 'حذف كل البيانات', 'resetTitle': 'حذف كل شيء؟', 'resetBody': 'سيتم مسح الدخل والفئات والمصروفات والأهداف والسجل من هذا الجهاز نهائيًا.',
      'about': 'حول', 'aboutBody': 'تطبيق ميزانية يعمل بالكامل على هاتفك. بياناتك لا تغادره أبدًا.', 'version': 'الإصدار',
      'errAmount': 'أدخل مبلغًا صحيحًا', 'errName': 'أدخل اسمًا (حتى 24 حرفًا)', 'errNotEnough': 'أكبر من مدخراتك',
      'confirmDeleteTitle': 'حذف؟', 'confirmDeleteBody': 'لا يمكن التراجع عن هذا الإجراء.',
      'legalTitle': 'شروط الاستخدام والخصوصية',
      'legalBody': 'مسودة وليست استشارة قانونية.\n\nالخصوصية\nيحتفظ Budgedz بكل شيء على جهازك. لا حساب ولا خادم ولا تحليلات ولا إعلانات. لا يُرسَل شيء إلى المطوّر أو إلى أي طرف آخر.\nالمخزَّن على جهازك: دخلك وفئاتك ومصروفاتك وملاحظاتك وأهداف الادخار والإعدادات. استخدم «تصدير البيانات» لنسخها و«حذف كل البيانات» لمسحها. وحذف التطبيق يمسحها أيضًا.\n\nالشروط\nBudgedz أداة تخطيط وليس نصيحة مالية. النتائج بقدر دقة ما تُدخله. يُقدَّم التطبيق كما هو دون أي ضمان، والمطوّر غير مسؤول عن القرارات المبنية عليه. القانون الواجب التطبيق: الجزائر.\n\nللتواصل: $kContactEmail',
    },
  };
}
