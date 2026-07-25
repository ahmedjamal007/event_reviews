from django.db import migrations

# Halls of قاعة الصداقة with their seating capacities, from the venue's
# Wikipedia page: https://ar.wikipedia.org/wiki/قاعة_الصداقة
# Capacities marked "(estimate)" are not listed there and are reasonable
# defaults you can edit in the Django admin.
HALLS = [
    {"name_ar": "القاعة الرئاسية", "floor": 0, "capacity": 2000},
    {"name_ar": "القاعة الدولية", "floor": 0, "capacity": 1200},
    {"name_ar": "صالة المآدب", "floor": 0, "capacity": 1000},
    {"name_ar": "قاعة الطيب صالح", "floor": 5, "capacity": 350},
    {"name_ar": "صالة توتيل", "floor": 0, "capacity": 300},
    {"name_ar": "قاعة إفريقيا", "floor": 4, "capacity": 150},
    {"name_ar": "قاعة أم درمان", "floor": 6, "capacity": 75},
    {"name_ar": "قاعة البركل", "floor": 2, "capacity": 70},
    {"name_ar": "قاعة اركويت", "floor": 2, "capacity": 70},
    {"name_ar": "قاعة جبل مرة", "floor": 2, "capacity": 60},
    {"name_ar": "قاعة الخرطوم", "floor": 4, "capacity": 60},
    {"name_ar": "قاعة السودان", "floor": 4, "capacity": 60},
    {"name_ar": "صالة المعارض الكبرى", "floor": 0, "capacity": 500},  # (estimate)
    {"name_ar": "قاعة السينما", "floor": 0, "capacity": 250},  # (estimate)
    {"name_ar": "خشبة المسرح", "floor": 0, "capacity": 800},  # (estimate)
]


def seed_halls(apps, schema_editor):
    Hall = apps.get_model("events", "Hall")
    Event = apps.get_model("events", "Event")

    for hall in HALLS:
        Hall.objects.get_or_create(name_ar=hall["name_ar"], defaults=hall)

    # Any existing event with no hall gets the main hall, so nothing is orphaned.
    default_hall = Hall.objects.get(name_ar="القاعة الرئاسية")
    Event.objects.filter(hall__isnull=True).update(hall=default_hall)


def unseed_halls(apps, schema_editor):
    Hall = apps.get_model("events", "Hall")
    Hall.objects.filter(name_ar__in=[h["name_ar"] for h in HALLS]).delete()


class Migration(migrations.Migration):
    dependencies = [("events", "0002_hall_remove_event_hall_name_event_hall")]
    operations = [migrations.RunPython(seed_halls, unseed_halls)]
