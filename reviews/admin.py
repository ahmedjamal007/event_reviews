from django.contrib import admin

from .models import Answer, Question, Review


@admin.register(Question)
class QuestionAdmin(admin.ModelAdmin):
    list_display = ("text_ar", "question_type", "is_required", "order", "is_active")
    list_editable = ("order", "is_active")


class AnswerInline(admin.TabularInline):
    model = Answer
    extra = 0
    readonly_fields = ("question", "value_int", "value_bool", "value_text")
    can_delete = False


@admin.register(Review)
class ReviewAdmin(admin.ModelAdmin):
    list_display = ("id", "ticket", "created_at")
    list_filter = ("ticket__event",)
    inlines = [AnswerInline]
