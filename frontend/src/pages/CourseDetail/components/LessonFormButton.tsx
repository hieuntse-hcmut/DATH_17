import { faPen } from "@fortawesome/free-solid-svg-icons";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { useToast } from "~/components/Toast/context";
import { getErrorMessage } from "~/utils/getErrorMessage";
import {
    useAddNewLesson,
    useDeleteLesson,
    useUpdateLesson,
} from "../services/courseDetail.mutation";
import type { ILesson } from "../services/courseDetail.type";
import { useGetMaterials } from "../services/courseDetail.query";
import { isVideoMaterial } from "../services/material.util";
import FormModal from "./FormModal";

interface Props {
    courseId?: number;
    chapterId: number;
    chapterTitle?: string;
    nextOrderIndex?: number; // dùng khi thêm
    isEdit?: boolean;
    lesson?: ILesson;
    onDeleted?: (lessonId: number) => void;
}

export default function LessonFormButton({
    courseId,
    chapterId,
    chapterTitle,
    nextOrderIndex = 0,
    isEdit = false,
    lesson,
    onDeleted,
}: Readonly<Props>) {
    const { t } = useTranslation("courseDetail");
    const toast = useToast();
    const [open, setOpen] = useState(false);
    const canEdit = isEdit && !!lesson;

    const [title, setTitle] = useState("");

    const [length, setLength] = useState("");
    const { data: materials, isLoading } = useGetMaterials(courseId, chapterId, open && canEdit ? lesson.id : undefined);
    const mediaType = materials?.some(isVideoMaterial) ? "VIDEO"
        : materials?.some((m) => m.fileType === "PDF") ? "PDF" : null;
    const add = useAddNewLesson(courseId, chapterId);
    const update = useUpdateLesson(courseId, chapterId, lesson?.id);
    const remove = useDeleteLesson(courseId, chapterId, lesson?.id);
    const pending = add.isPending || update.isPending || remove.isPending;

    const openModal = () => {
        setTitle(canEdit ? lesson.title : "");
        setLength(String(lesson?.totalLength ?? ""));
        setOpen(true);
    };
    const close = () => setOpen(false);

    const onError = (err: unknown) =>
        toast.error(getErrorMessage(err, t("notFound")));

    const handleSubmit = () => {
        const value = title.trim();
        if (!value) return;

        if (canEdit) {
            update.mutate(
                {
                    title: value,
                    orderIndex: lesson.orderIndex,
                    contentType: mediaType ?? (lesson.totalLength ? "VIDEO" : "TEXT"),
                    totalLength: mediaType && length ? Number(length) : lesson.totalLength,
                },
                {
                    onSuccess: () => {
                        toast.success(t("lesson.updated"));
                        close();
                    },
                    onError,
                },
            );
            return;
        }

        add.mutate(
            { title: value, orderIndex: nextOrderIndex, contentType: "TEXT" },
            {
                onSuccess: () => {
                    toast.success(t("lesson.added"));
                    close();
                },
                onError,
            },
        );
    };

    const handleDelete = () => {
        if (!lesson) return;
        remove.mutate(undefined,
            {
                onSuccess: () => {
                    toast.success(t("lesson.deleted"));
                    close();
                    onDeleted?.(lesson.id);
                },
                onError,
            },
        );
    };

    const unchanged = canEdit && title.trim() === lesson.title && length === String(lesson.totalLength ?? "")

    return (
        <>
            {canEdit ? (
                <button
                    type="button"
                    onClick={openModal}
                    title={t("lesson.edit")}
                    aria-label={t("lesson.edit")}
                    className="cursor-pointer rounded-lg p-1 text-xs text-fg-muted hover:bg-surface hover:text-primary"
                >
                    <FontAwesomeIcon icon={faPen} />
                </button>
            ) : (
                <button
                    type="button"
                    onClick={openModal}
                    className="w-full cursor-pointer rounded-xl border border-dashed border-border px-3 py-2 text-sm text-link hover:bg-surface"
                >
                    {t("lesson.addButton")}
                </button>
            )}

            {open && (
                <FormModal
                    title={canEdit ? t("lesson.editTitle") : t("lesson.addTitle")}
                    subtitle={chapterTitle}
                    submitLabel={canEdit ? t("editChapter.save") : t("add")}
                    submitDisabled={!title.trim() || unchanged || isLoading}
                    pending={pending}
                    confirmDeleteText={t("lesson.confirmDelete")}
                    onClose={close}
                    onSubmit={handleSubmit}
                    onDelete={canEdit ? handleDelete : undefined}
                >
                    <div className="space-y-1">
                        <label htmlFor="lesson-title" className="text-sm text-fg-muted">
                            {t("lesson.name")}
                        </label>
                        <input
                            id="lesson-title"
                            value={title}
                            onChange={(e) => setTitle(e.target.value)}
                            placeholder={t("lesson.placeholder")}
                            className="w-full rounded-lg border border-border bg-surface px-3 py-2 text-sm text-fg outline-none focus:border-primary"
                        />
                    </div>
                    {mediaType && (
                        <label className="block space-y-1 text-sm text-fg-muted">
                            {t(mediaType === "PDF" ? "lesson.pages" : "lesson.seconds")}
                            <input
                                type="number" min={1} max={2147483647} step={1} required
                                value={length}
                                onChange={(event) => setLength(event.target.value)}
                                className="w-full rounded-lg border border-border bg-surface px-3 py-2 text-fg"
                            />
                        </label>
                    )}
                </FormModal>
            )}
        </>
    );
}