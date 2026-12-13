import { useMutation, useQueryClient } from "@tanstack/react-query";
import { useState } from "react";
import { useTranslation } from "react-i18next";
import { postApi } from "~/config/axiosClient";
import { useToast } from "~/components/Toast/context";

export default function AddStudent({ courseId, admin }: { courseId: number; admin: boolean }) {
    const { t } = useTranslation("myCourses");
    const [open, setOpen] = useState(false);
    const [student, setStudent] = useState("");
    const [override, setOverride] = useState(false);
    const [reason, setReason] = useState("");
    const toast = useToast();
    const client = useQueryClient();
    const close = () => {
        setOpen(false);
        setStudent("");
        setOverride(false);
        setReason("");
    };
    const mutation = useMutation({
        mutationFn: () => postApi("/courses/" + courseId + "/enrollments", {
            studentId: Number(student),
            adminOverride: admin && override,
            reason: admin && override ? reason.trim() : undefined,
        }),
        onSuccess: () => {
            toast.success(t("studentAdded", { id: student }));
            close();
            void client.invalidateQueries({ queryKey: ["managedAnalyticsCourses"] });
        },
        onError: (error) => toast.error(error.message),
    });
    const button = "rounded-lg border border-border px-3 py-2 text-sm text-primary hover:bg-surface-muted";
    if (!open) return <button type="button" className={button} onClick={() => setOpen(true)}>{t("addStudent")}</button>;
    return (
        <form className="flex flex-wrap items-center gap-3 py-2 text-sm" onSubmit={(event) => {
            event.preventDefault();
            if (mutation.isPending || (override && (!reason.trim() || !window.confirm(t("confirmOverride"))))) return;
            mutation.mutate();
        }}>
            <label>{t("studentId")} <input className={button} type="number" min={1} max={Number.MAX_SAFE_INTEGER}
                required value={student} onChange={event => setStudent(event.target.value)} disabled={mutation.isPending} /></label>
            {admin && <label><input type="checkbox" checked={override} disabled={mutation.isPending}
                onChange={event => setOverride(event.target.checked)} /> {t("override")}</label>}
            {admin && override && <input className={button} aria-label={t("reason")} placeholder={t("reason")}
                value={reason} required maxLength={1000} onChange={event => setReason(event.target.value)} />}
            <button type="submit" className={button} disabled={mutation.isPending}>{t("addStudent")}</button>
            <button type="button" className={button} onClick={close} disabled={mutation.isPending}>{t("cancelAdd")}</button>
        </form>
    );
}
