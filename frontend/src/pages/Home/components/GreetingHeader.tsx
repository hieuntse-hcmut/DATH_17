import { useTranslation } from "react-i18next";

export default function GreetingHeader({ name }: { name: string }) {
    const { t } = useTranslation("home");

    return (
        <header className="space-y-2">
            <h1 className="text-3xl font-bold text-fg">
                {t("greeting", { name })} <span aria-hidden>👋</span>
            </h1>
            <p className="text-sm text-fg-muted">{t("subtitle")}</p>
        </header>
    );
}
