import { useState } from "react";
import { Link, useParams } from "react-router";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { deleteApi, getApi } from "~/config/axiosClient";
import { quizApi } from "./services/quiz.api";
import type { IQuizQuestionPayload, QuestionType, QuizQuestion, QuizDetail } from "./services/quiz.type";
import { useMe } from "~/services/me.query";
import { useTranslation } from "react-i18next";

const initialQuestion = (): IQuizQuestionPayload => ({
  content: "",
  type: "SINGLE_CHOICE",
  options: [
    { content: "", correct: true },
    { content: "", correct: false },
  ],
});

export default function QuestionBank() {
  const { courseId: courseParam, quizId: quizParam } = useParams();
  const courseId = Number(courseParam);
  const quizId = Number(quizParam);
  const { t } = useTranslation("quiz");
  const { data: me } = useMe();
  const staff = me?.role === "LECTURER" || me?.role === "ADMIN";
  const queryClient = useQueryClient();
  const [editing, setEditing] = useState<number | null>(null);
  const [draft, setDraft] = useState<IQuizQuestionPayload>(initialQuestion);
  const [search, setSearch] = useState("");
  const [error, setError] = useState("");
  const quiz = useQuery({
    queryKey: ["quizForQuestionBank", courseId, quizId],
    queryFn: () => getApi<QuizDetail>(`/courses/${courseId}/quizzes/${quizId}`),
    enabled: staff && Number.isFinite(quizId),
  });
  const readonly = quiz.data?.quiz.status !== "DRAFT";

  const { data: questions, isLoading } = useQuery({
    queryKey: ["quizQuestionsBank", courseId, quizId],
    queryFn: () => quizApi.quizQuestions(courseId, quizId),
    enabled: staff && Number.isFinite(courseId) && Number.isFinite(quizId),
  });

  const save = useMutation({
    mutationFn: () => editing == null
      ? quizApi.createQuizQuestion(courseId, quizId, draft)
      : quizApi.updateQuizQuestion(courseId, quizId, editing, draft),
    onSuccess: () => {
      setEditing(null);
      setDraft(initialQuestion());
      setError("");
      void queryClient.invalidateQueries({ queryKey: ["quizQuestionsBank", courseId, quizId] });
    },
    onError: (cause: Error) => setError(cause.message),
  });

  const remove = useMutation({
    mutationFn: (id: number) => deleteApi<void>(`/courses/${courseId}/quizzes/${quizId}/questions/${id}`),
    onSuccess: () => void queryClient.invalidateQueries({ queryKey: ["quizQuestionsBank", courseId, quizId] }),
    onError: (cause: Error) => setError(cause.message),
  });

  const open = (question: QuizQuestion) => {
    setEditing(question.id);
    setDraft({
      content: question.content,
      type: question.type === "TRUE_FALSE" ? "SINGLE_CHOICE" : question.type,
      options: question.options.map((option) => ({
        content: option.content,
        correct: !!option.correct,
      })),
    });
    setError("");
  };

  const updateType = (type: QuestionType) => {
    setDraft((current) => ({
      ...current,
      type,
      options: current.options.map((option, i) => ({
        ...option,
        correct: type === "MULTIPLE_CHOICE" ? option.correct : i === 0,
      })),
    }));
  };

  if (!staff) return <p className="p-8 text-danger">403 — {t("edit.forbidden")}</p>;

  return (
    <div className="mx-auto max-w-5xl px-4 py-8 text-fg">
      <Link to={`/courses/${courseId}/quizzes`} className="text-sm text-link">← {t("attempt.back")}</Link>
      <h1 className="mt-3 text-2xl font-bold">{t("edit.bank", "Ngân hàng câu hỏi")}</h1>
      <p className="mt-2 text-sm text-fg-muted">{quiz.data?.quiz.title}</p>
      {quiz.isLoading && <p className="mt-4 text-fg-muted">{t("stats.loading")}</p>}
      {quiz.isError && <p role="alert" className="mt-4 text-danger">{t("stats.loadError")}</p>}
      {readonly && <p className="mt-4 rounded-lg border border-border bg-surface p-3 text-sm text-fg-muted">{t("edit.publishedReadOnly")}</p>}
      <div className="mt-5 grid gap-6 lg:grid-cols-2">
        <section className="rounded-2xl border border-border bg-surface p-5">
          <input
            aria-label="Search questions"
            placeholder={t("edit.searchQuestions", "Tìm câu hỏi")}
            value={search}
            onChange={(event) => setSearch(event.target.value)}
            className="mb-4 w-full rounded-lg border border-border bg-page px-3 py-2"
          />
          {isLoading && <p>…</p>}
          <ul className="space-y-2">
            {questions?.filter((q) => q.content.toLowerCase().includes(search.toLowerCase())).map((q) => (
              <li key={q.id} className="rounded-lg border border-border p-3">
                <p className="break-words text-sm font-medium">{q.content}</p>
                <p className="mt-1 text-xs text-fg-muted">#{q.id} · {q.type}</p>
                <div className="mt-2 flex gap-3 text-sm">
                  <button type="button" disabled={readonly} onClick={() => open(q)} className="text-link">
                    {t("edit.edit")}
                  </button>
                  <button
                    type="button"
                    disabled={readonly}
                    onClick={() => {
                      if (window.confirm(t("edit.confirmDelete", "Xóa câu hỏi chưa được sử dụng?"))) {
                        remove.mutate(q.id);
                      }
                    }}
                    className="text-danger"
                  >
                    {t("edit.delete")}
                  </button>
                </div>
              </li>
            ))}
          </ul>
        </section>

        <section className="self-start rounded-2xl border border-border bg-surface p-5" hidden={readonly}>
          <h2 className="font-semibold">{editing == null
            ? t("edit.addQuestion", "Tạo câu hỏi")
            : t("edit.editQuestion", "Chỉnh sửa câu hỏi")}</h2>
          <label className="mt-4 grid gap-1 text-sm">
            {t("edit.questionText")}
            <textarea
              value={draft.content}
              rows={3}
              onChange={(event) => setDraft((value) => ({ ...value, content: event.target.value }))}
              className="rounded-lg border border-border bg-page px-3 py-2"
            />
          </label>
          <label className="mt-3 grid gap-1 text-sm">
            {t("edit.questionType", "Loại câu hỏi")}
            <select
              value={draft.type}
              onChange={(event) => updateType(event.target.value as QuestionType)}
              className="rounded-lg border border-border bg-page px-3 py-2"
            >
              <option value="SINGLE_CHOICE">{t("edit.singleChoice", "Một đáp án")}</option>
              <option value="MULTIPLE_CHOICE">{t("edit.multipleChoice", "Nhiều đáp án")}</option>
            </select>
          </label>
          {draft.options.map((option, index) => (
            <div key={index} className="mt-3 flex items-center gap-2">
              <input
                type={draft.type === "MULTIPLE_CHOICE" ? "checkbox" : "radio"}
                name="correctOption"
                checked={option.correct}
                onChange={() => setDraft((old) => ({
                  ...old,
                  options: old.options.map((o, i) => ({
                    ...o,
                    correct: old.type === "MULTIPLE_CHOICE"
                      ? i === index ? !o.correct : o.correct
                      : i === index,
                  })),
                }))}
                aria-label={`Correct option ${index + 1}`}
              />
              <input
                value={option.content}
                onChange={(event) => setDraft((old) => ({
                  ...old,
                  options: old.options.map((o, i) => i === index
                    ? { ...o, content: event.target.value } : o),
                }))}
                className="min-w-0 flex-1 rounded-lg border border-border bg-page px-3 py-2 text-sm"
                placeholder={`Option ${index + 1}`}
              />
              <button
                type="button"
                disabled={draft.options.length <= 2}
                className="text-danger disabled:opacity-40"
                onClick={() => setDraft((old) => ({
                  ...old,
                  options: old.options.filter((_, i) => i !== index),
                }))}
              >×</button>
            </div>
          ))}
          <button
            type="button"
            className="mt-3 text-sm text-link"
            onClick={() => setDraft((old) => ({
              ...old,
              options: [...old.options, { content: "", correct: false }],
            }))}
          >
            {t("edit.addOption")}
          </button>
          {error && <p role="alert" className="mt-3 text-sm text-danger">{error}</p>}
          <div className="mt-5 flex gap-3">
            <button
              type="button"
              disabled={save.isPending || !draft.content.trim() || readonly || draft.options.length < 2
                || draft.options.some((option) => !option.content.trim())
                || (draft.type === "MULTIPLE_CHOICE"
                  ? draft.options.filter((option) => option.correct).length < 2
                  : draft.options.filter((option) => option.correct).length !== 1)}
              onClick={() => save.mutate()}
              className="rounded-lg bg-primary px-5 py-2 text-sm font-semibold text-on-primary disabled:opacity-50"
            >{t("edit.done")}</button>
            <button
              type="button"
              onClick={() => { setEditing(null); setDraft(initialQuestion()); setError(""); }}
              className="rounded-lg border border-border px-5 py-2 text-sm"
            >{t("confirm.cancel")}</button>
          </div>
        </section>
      </div>
    </div>
  );
}
