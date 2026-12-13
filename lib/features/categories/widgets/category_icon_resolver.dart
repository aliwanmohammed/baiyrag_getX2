import 'package:flutter/material.dart';

/// Central semantic icon resolver for categories.
/// Keeps Home and Categories screens visually consistent when a backend
/// category does not provide an image.
class CategoryIconResolver {
  CategoryIconResolver._();

  static IconData resolve(String rawName) {
    if (rawName.trim().isEmpty) return Icons.category_outlined;

    var name = rawName.trim().toLowerCase();
    name = name
        .replaceAll(RegExp(r'[\u064B-\u065F\u0670]'), '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ة', 'ه')
        .replaceAll('ى', 'ي');

    bool any(List<String> words) => words.any((word) => name.contains(word));

    if (any(['لبن','حليب','جبن','قشط','زبد','زباد','dairy','milk','cheese','butter','yogurt'])) {
      return Icons.egg_alt_outlined;
    }
    if (any(['مشروب','عصير','عصاير','مياه','ماي','ماء','شاي','قهو','غازي','beverage','drink','juice','water','tea','coffee','soda'])) {
      return Icons.local_drink_outlined;
    }
    if (any(['خضار','خضروات','فواكه','فاكه','طازج','تمر','تمور','vegetable','fruit','fresh','date'])) {
      return Icons.eco_outlined;
    }
    if (any(['لحم','لحوم','دجاج','دواجن','سمك','اسماك','بحري','meat','chicken','poultry','fish','seafood'])) {
      return Icons.set_meal_outlined;
    }
    if (any(['مخبوز','خبز','معجن','كيك','حلوي','حلي','شوكولات','بسكويت','bakery','bread','pastry','cake','sweet','dessert','chocolate'])) {
      return Icons.bakery_dining_outlined;
    }
    if (any(['وجب','خفيف','سناك','شيبس','تسال','مكسر','مقرمش','فشار','snack','chips','nuts','popcorn','cracker'])) {
      return Icons.fastfood_outlined;
    }
    if (any(['مجمد','مثلج','ايسكريم','ايس كريم','بوظ','frozen','ice cream','icecream'])) {
      return Icons.ac_unit_outlined;
    }
    if (any(['عرض','عروض','خصومات','تخفيض','كوبون','توفير','offer','deal','discount','sale','coupon'])) {
      return Icons.local_offer_rounded;
    }
    if (any(['نظاف','منظف','غسيل','مطهر','صابون','شامبو','cleaning','detergent','wash','soap','disinfectant'])) {
      return Icons.cleaning_services_outlined;
    }
    if (any(['عناي','تجميل','عطر','عطور','مكياج','صيدل','صحي','personal','care','beauty','perfume','pharmacy','health'])) {
      return Icons.sanitizer_outlined;
    }
    if (any(['طفل','اطفال','رضيع','رضع','حفاض','بيبي','baby','kids','diaper','infant'])) {
      return Icons.child_care_outlined;
    }
    if (any(['تموين','بقال','معلب','ارز','رز','زيت','سكر','بهار','عطار','بقول','حبوب','طحين','دقيق','مكرون','صلص','pantry','grocery','canned','rice','oil','sugar','spice','pasta','flour','grain'])) {
      return Icons.kitchen_outlined;
    }
    return Icons.category_outlined;
  }
}
