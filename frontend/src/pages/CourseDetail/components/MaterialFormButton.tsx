import { faPen } from "@fortawesome/free-solid-svg-icons";
import { FontAwesomeIcon } from "@fortawesome/react-fontawesome";
import { useState } from "react";
import { useQueryClient } from "@tanstack/react-query";
import { uploadMaterialFile } from "../services/courseDetail.api";
import { useTranslation } from "react-i18next";
import { useToast } from "~/components/Toast/context";
import { getErrorMessage } from "~/utils/getErrorMessage";
import {
    useAddMaterial,
    useDeleteMaterial,
    useUpdateMaterial,
} from "../services/courseDetail.mutation";
import { getYouTubeDuration, getYouTubeId } from "../services/youtube";
import FormModal from "./FormModal";
import type { IMaterial } from "../services/courseDetail.type";

const FILE_TYPES = ["PDF", "VIDEO", "DOCX", "IMAGE", "PPTX"];

interface Props {
    courseId?: number;
    chapterId?: number;
    lessonId?: number;
    lessonTitle?: string;
    isEdit?: boolean;
    material?: IMaterial;
}

export default function MaterialFormButton({
    courseId,
    chapterId,
    lessonId,
    lessonTitle,
    isEdit = false,
    material,
}: Readonly<Props>) {
    const { t } = useTranslation("courseDetail");
    const toast = useToast();
    const [open, setOpen] = useState(false);
    const canEdit = isEdit && !!material;

    const [title, setTitle] = useState("");
    const [fileUrl, setFileUrl] = useState("");
    const [fileType, setFileType] = useState(FILE_TYPES[0]);
    const [selectedFile, setSelectedFile] = useState<File | null>(null);
    const [uploadMode, setUploadMode] = useState(false);
    const [uploading, setUploading] = useState(false);
    const queryClient = useQueryClient();

    const add = useAddMaterial(courseId, chapterId, lessonId);
    const update = useUpdateMaterial(courseId, chapterId, lessonId, material?.id);
    const remove = useDeleteMaterial(courseId, chapterId, lessonId, material?.id);
    const [readingDuration, setReadingDuration] = useState(false);
    const pending = readingDuration || uploading || add.isPending || update.isPending || remove.isPending;

    const openModal = () => {
        setSelectedFile(null);
        setUploadMode(false);
        setTitle(canEdit ? material.title : "");
        setFileUrl(canEdit ? material.fileUrl : "");
        setFileType(canEdit ? material.fileType : FILE_TYPES[0]);
        setOpen(true);
    };
    const close = () => setOpen(false);

    const onError = (err: unknown) =>
        toast.error(getErrorMessage(err, t("notFound")));

    const payload = { title: title.trim(), fileUrl: fileUrl.trim(), fileType };

    const handleSubmit = async () => {
        if (uploadMode) {
            if (!selectedFile || !title.trim()) return;
            setUploading(true);
            try {
                await uploadMaterialFile(
                    courseId!, chapterId!, lessonId!, title.trim(),
                    selectedFile, canEdit ? material.id : undefined,
                );
                await Promise.all([
                    queryClient.invalidateQueries({
                        queryKey: ["materials", courseId, chapterId, lessonId],
                    }),
                    queryClient.invalidateQueries({
                        queryKey: ["course-toc", courseId],
                    }),
                ]);
                toast.success(canEdit ? t("material.updated") : t("material.added"));
                close();
            } catch (error) {
                onError(error);
            } finally {
                setUploading(false);
            }
            return;
        }

        let body: typeof payload & { totalLength?: number } = payload;
        if (fileType === "VIDEO") {
            setReadingDuration(true);
            try {
                const id = getYouTubeId(payload.fileUrl);
                const duration = id ? await getYouTubeDuration(id) : null;
                if (!duration) {
                    toast.error("Cannot read YouTube video duration. Check the URL and try again.");
                    return;
                }
                body = { ...payload, totalLength: duration };
            } finally {
                setReadingDuration(false);
            }
        }
        if (canEdit) {
            update.mutate(body,
                {
                    onSuccess: () => {
                        toast.success(t("material.updated"));
                        close();
                    },
                    onError,
                },
            );
            return;
        }

        add.mutate(body,
            {
                onSuccess: () => {
                    toast.success(t("material.added"));
                    close();
                },
                onError,
            },
        );
    };

    const handleDelete = () => {
        if (!material) return;
        remove.mutate(undefined,
            {
                onSuccess: () => {
                    toast.success(t("material.deleted"));
                    close();
                },
                onError,
            },
        );
    };

    const unchanged =
        canEdit &&
        payload.title === material.title &&
        payload.fileUrl === material.fileUrl &&
        fileType === material.fileType;

    const inputCls =
        "w-full rounded-lg border border-border bg-surface px-3 py-2 text-sm text-fg outline-none focus:border-primary";

    return (
        <>
            {canEdit ? (
                <button
                    type="button"
                    onClick={openModal}
                    title={t("material.edit")}
                    aria-label={t("material.edit")}
                    className="cursor-pointer rounded-lg p-2 text-xs text-fg-muted hover:bg-surface-muted hover:text-primary"
                >
                    <FontAwesomeIcon icon={faPen} />
                </button>
            ) : (
                <button
                    type="button"
                    onClick={openModal}
                    className="cursor-pointer w-full rounded-xl border border-dashed border-border px-3 py-2 text-sm text-link hover:bg-surface"
                >
                    {t("material.addButton")}
                </button>
            )}

            {open && (
                <FormModal
                    title={canEdit ? t("material.editTitle") : t("material.addTitle")}
                    subtitle={lessonTitle}
                    submitLabel={canEdit ? t("editChapter.save") : t("add")}
                    submitDisabled={uploadMode
                        ? !title.trim() || !selectedFile
                        : !payload.title || !payload.fileUrl || (unchanged && fileType !== "VIDEO")}
                    pending={pending}
                    confirmDeleteText={t("material.confirmDelete")}
                    onClose={close}
                    onSubmit={handleSubmit}
                    onDelete={canEdit ? handleDelete : undefined}
                >
                    <div className="space-y-1">
                        <label htmlFor="material-title" className="text-sm text-fg-muted">
                            {t("material.name")}
                        </label>
                        <input
                            id="material-title"
                            value={title}
                            onChange={(e) => setTitle(e.target.value)}
                            className={inputCls}
                        />
                    </div>

                    <div className="flex gap-2" role="group" aria-label="Material source">
                        <button
                            type="button"
                            onClick={() => setUploadMode(false)}
                            className={`${inputCls} ${!uploadMode ? "border-primary" : ""}`}
                        >
                            {t("material.urlMode", "Link")}
                        </button>
                        <button
                            type="button"
                            onClick={() => setUploadMode(true)}
                            className={`${inputCls} ${uploadMode ? "border-primary" : ""}`}
                        >
                            {t("material.uploadMode", "Upload file")}
                        </button>
                    </div>

                    {uploadMode ? (
                        <div className="space-y-1">
                            <label htmlFor="material-file" className="text-sm text-fg-muted">
                                {t("material.selectFile", "Select PDF, DOCX, PPTX or image (max 20 MB)")}
                            </label>
                            <input
                                id="material-file"
                                type="file"
                                accept=".pdf,.docx,.pptx,.png,.jpg,.jpeg"
                                onChange={(event) => setSelectedFile(event.target.files?.[0] ?? null)}
                                className={inputCls}
                            />
                        </div>
                    ) : (
                    <>
                    <div className="space-y-1">
                        <label htmlFor="material-url" className="text-sm text-fg-muted">
                            {t("material.url")}
                        </label>
                        <input
                            id="material-url"
                            type="url"
                            value={fileUrl}
                            onChange={(e) => setFileUrl(e.target.value)}
                            placeholder="https://..."
                            className={inputCls}
                        />
                    </div>

                    <div className="space-y-1">
                        <label htmlFor="material-type" className="text-sm text-fg-muted">
                            {t("material.type")}
                        </label>
                        <select
                            id="material-type"
                            value={fileType}
                            onChange={(e) => setFileType(e.target.value)}
                            className={inputCls}
                        >
                            {FILE_TYPES.map((ft) => (
                                <option key={ft} value={ft}>
                                    {ft}
                                </option>
                            ))}
                        </select>
                    </div>
                    </>
                    )}
                </FormModal>
            )}
        </>
    );
}