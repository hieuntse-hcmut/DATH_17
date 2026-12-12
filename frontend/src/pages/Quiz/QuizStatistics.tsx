import { useMemo, useState } from "react";
import { Link, useParams } from "react-router";
import { useQuery } from "@tanstack/react-query";
import { useTranslation } from "react-i18next";
import { useMe } from "~/services/me.query";
import { quizApi } from "./services/quiz.api";
import type { QuizStatistics } from "./services/quiz.type";

type AttemptRow = QuizStatistics["attempts"][number];

type StatusFilter = "ALL" | "GRADED" | "IN_PROGRESS";

function duration(start: string, end: string | null): string {
  if (!end) return "—";
  const elapsed = new Date(end).getTime() - new Date(start).getTime();
  if (!Number.isFinite(elapsed) || elapsed < 0) return "—";
  const seconds = Math.floor(elapsed / 1000);
  return `${Math.floor(seconds / 3600).toString().padStart(2, "0")}:${Math.floor(seconds % 3600 / 60).toString().padStart(2, "0")}:${(seconds % 60).toString().padStart(2, "0")}`;
}

function csvCell(value: string | number): string {
  return `"${String(value).replaceAll('"', '""')}"`;
}

export default function QuizStatisticsPage() {
  const { courseId: courseParam, quizId: quizParam } = useParams();
  const courseId = Number(courseParam);
  const quizId = Number(quizParam);
  const { t, i18n } = useTranslation("quiz");
  const me = useMe();
  const [filter, setFilter] = useState<StatusFilter>("ALL");
  const [search, setSearch] = useState("");
  const staff = me.data?.role === "LECTURER" || me.data?.role === "ADMIN";
  const validIds = Number.isSafeInteger(courseId) && courseId > 0 && Number.isSafeInteger(quizId) && quizId > 0;

  const stats = useQuery({
    queryKey: ["quizStatistics", courseId, quizId],
    queryFn: () => quizApi.stats(courseId, quizId),
    enabled: staff && validIds,
    retry: 1,
  });

  const rows = useMemo(() => (stats.data?.attempts ?? []).filter((row) => {
    const matchesStatus = filter === "ALL" || (filter === "GRADED"
      ? row.status === "GRADED" || row.status === "SUBMITTED"
      : row.status === "IN_PROGRESS");
    return matchesStatus && row.username.toLocaleLowerCase().includes(search.trim().toLocaleLowerCase());
  }), [stats.data, filter, search]);

  const formatTime = (time: string | null) => time
    ? new Intl.DateTimeFormat(i18n.language, { dateStyle: "short", timeStyle: "medium" }).format(new Date(time))
    : "—";

  const exportCsv = () => {
    const columns = ["Student", "Attempt", "Status", "Score", "Started", "Submitted", "Elapsed (HH:MM:SS)"];
    const content = [columns, ...rows.map((row: AttemptRow) => [
      row.username,
      row.attemptNumber,
      row.status,
      row.score ?? "",
      row.startTime,
      row.submitTime ?? "",
      duration(row.startTime, row.submitTime),
    ])].map((record) => record.map(csvCell).join(",")).join("\r\n");
    const url = URL.createObjectURL(new Blob(["\uFEFF", content], { type: "text/csv;charset=utf-8" }));
    const anchor = document.createElement("a");
    anchor.href = url;
    anchor.download = `quiz-${quizId}-attempts.csv`;
    anchor.click();
    URL.revokeObjectURL(url);
  };

  if (me.isLoading) return <p className="p-8 text-fg-muted">{t("stats.loading")}</p>;
  if (me.isError) return <p role="alert" className="p-8 text-danger">{t("stats.loadError")}</p>;
  if (!staff) return <p className="p-8 text-danger">403 — {t("edit.forbidden")}</p>;
  if (!validIds) return <p role="alert" className="p-8 text-danger">{t("stats.loadError")}</p>;

  const data = stats.data;
  const cards = data ? [
    { label: t("stats.enrolled"), value: data.enrolledStudents },
    { label: t("stats.participants"), value: data.participants },
    { label: t("stats.submissions"), value: data.submittedAttempts },
    { label: t("stats.average"), value: data.averageScore },
    { label: t("stats.highest"), value: data.maxScore },
    { label: t("stats.lowest"), value: data.minScore },
  ] : [];

  return (
    <main className="mx-auto max-w-6xl px-4 py-8 text-fg">
      <Link to={`/courses/${courseId}/quizzes`} className="text-sm text-link">← {t("attempt.back")}</Link>
      <h1 className="mt-3 text-2xl font-bold">{t("stats.title")}</h1>
      <p className="mt-1 text-sm text-fg-muted">{t("stats.description")}</p>

      {stats.isPending && <p className="mt-5 text-fg-muted">{t("stats.loading")}</p>}
      {stats.isError && (
        <div role="alert" className="mt-5 rounded-xl border border-border bg-surface p-4 text-danger">
          <p>{t("stats.loadError")}: {stats.error.message}</p>
          <button type="button" onClick={() => void stats.refetch()} className="mt-2 text-sm text-link">
            {t("stats.retry")}
          </button>
        </div>
      )}

      {data && (
        <>
          <div className="mt-5 grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
            {cards.map((card) => (
              <div key={card.label} className="rounded-xl border border-border bg-surface p-5">
                <p className="text-sm text-fg-muted">{card.label}</p>
                <p className="mt-2 text-2xl font-bold">{card.value}</p>
              </div>
            ))}
          </div>

          <section className="mt-6 rounded-xl border border-border bg-surface">
            <div className="flex flex-wrap items-center justify-between gap-3 border-b border-border p-4">
              <h2 className="font-semibold">{t("stats.attemptHistory")}</h2>
              <button type="button" onClick={exportCsv} disabled={rows.length === 0}
                className="rounded-lg bg-primary px-4 py-2 text-sm font-semibold text-on-primary disabled:opacity-50">
                {t("stats.export")}
              </button>
            </div>
            <div className="flex flex-wrap gap-3 p-4">
              <input
                aria-label={t("stats.search")}
                placeholder={t("stats.search")}
                value={search}
                onChange={(event) => setSearch(event.target.value)}
                className="min-w-52 flex-1 rounded-lg border border-border bg-page px-3 py-2 text-sm"
              />
              <select
                aria-label={t("stats.filter")}
                value={filter}
                onChange={(event) => setFilter(event.target.value as StatusFilter)}
                className="rounded-lg border border-border bg-page px-3 py-2 text-sm"
              >
                <option value="ALL">{t("stats.all")}</option>
                <option value="GRADED">{t("stats.finished")}</option>
                <option value="IN_PROGRESS">{t("stats.inProgress")}</option>
              </select>
            </div>
            <div className="overflow-x-auto">
              <table className="w-full min-w-[940px] text-left text-sm">
                <thead className="bg-surface-muted text-fg-muted">
                  <tr>
                    <th className="px-4 py-3">{t("stats.student")}</th>
                    <th className="px-4 py-3">{t("stats.attempt")}</th>
                    <th className="px-4 py-3">{t("stats.status")}</th>
                    <th className="px-4 py-3">{t("stats.score")}</th>
                    <th className="px-4 py-3">{t("stats.started")}</th>
                    <th className="px-4 py-3">{t("stats.submitted")}</th>
                    <th className="px-4 py-3">{t("stats.elapsed")}</th>
                  </tr>
                </thead>
                <tbody className="divide-y divide-border">
                  {rows.map((row) => (
                    <tr key={row.attemptId} className="hover:bg-surface-muted">
                      <td className="px-4 py-3 font-medium">{row.username}</td>
                      <td className="px-4 py-3">{row.attemptNumber}</td>
                      <td className="px-4 py-3">{t(`history.status.${row.status}`, { defaultValue: row.status })}</td>
                      <td className="px-4 py-3 font-semibold">{row.score ?? "—"}</td>
                      <td className="px-4 py-3">{formatTime(row.startTime)}</td>
                      <td className="px-4 py-3">{formatTime(row.submitTime)}</td>
                      <td className="px-4 py-3 font-mono tabular-nums">{duration(row.startTime, row.submitTime)}</td>
                    </tr>
                  ))}
                  {rows.length === 0 && (
                    <tr><td colSpan={7} className="px-4 py-8 text-center text-fg-muted">{t("stats.empty")}</td></tr>
                  )}
                </tbody>
              </table>
            </div>
            <p className="border-t border-border p-4 text-xs text-fg-muted">
              {t("stats.rows", { count: rows.length })}
            </p>
          </section>
        </>
      )}
    </main>
  );
}
