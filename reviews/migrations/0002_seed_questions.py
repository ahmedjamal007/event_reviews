from django.db import migrations

# The default review questions (Arabic). Admin can edit these later in the
# Django admin. Stars = 1..5, yes_no = نعم/لا, text = free text.
QUESTIONS = [
    {"text_ar": "التجربة العامة", "question_type": "stars", "is_required": True, "order": 1},
    {"text_ar": "نظافة القاعة", "question_type": "stars", "is_required": True, "order": 2},
    {"text_ar": "التنظيم والاستقبال", "question_type": "stars", "is_required": True, "order": 3},
    {"text_ar": "الصوت والإضاءة", "question_type": "stars", "is_required": True, "order": 4},
    {"text_ar": "التكييف والراحة", "question_type": "stars", "is_required": True, "order": 5},
    {"text_ar": "الضيافة", "question_type": "stars", "is_required": True, "order": 6},
    {"text_ar": "تعامل الموظفين", "question_type": "stars", "is_required": True, "order": 7},
    {"text_ar": "هل توصي أصدقاءك بالقاعة؟", "question_type": "yes_no", "is_required": True, "order": 8},
    {"text_ar": "اقتراحاتك لتحسين الخدمة", "question_type": "text", "is_required": False, "order": 9},
]


def seed_questions(apps, schema_editor):
    Question = apps.get_model("reviews", "Question")
    for q in QUESTIONS:
        Question.objects.get_or_create(order=q["order"], defaults=q)


def unseed_questions(apps, schema_editor):
    Question = apps.get_model("reviews", "Question")
    Question.objects.filter(order__in=[q["order"] for q in QUESTIONS]).delete()


class Migration(migrations.Migration):
    dependencies = [("reviews", "0001_initial")]
    operations = [migrations.RunPython(seed_questions, unseed_questions)]
