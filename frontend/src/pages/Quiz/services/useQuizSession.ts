import { useEffect } from "react";
import { postApi } from "~/config/axiosClient";
import { accessTokenStorage } from "~/config/accessTokenStorage";

// Renew before expiry, including when returning from a background tab.
// The server validates the token and caps the total session lifetime.
export function useQuizSession(active: boolean) {
  useEffect(() => {
    if (!active) return;
    let stopped = false;
    let busy = false;
    let timer: number;
    const schedule = (ms: number) => {
      window.clearTimeout(timer);
      if (!stopped) timer = window.setTimeout(check, ms);
    };
    async function check() {
      const token = accessTokenStorage.getAccessToken();
      if (!token || stopped || busy) return;
      busy = true;
      try {
        const payload = JSON.parse(atob(token.split(".")[1].replace(/-/g, "+").replace(/_/g, "/")));
        const remaining = Number(payload.exp) * 1000 - Date.now();
        if (!Number.isFinite(remaining) || remaining <= 0) return;
        const lead = Math.min(300_000, (payload.exp - payload.iat) * 300);
        if (remaining > lead) {
          schedule(remaining - lead);
          return;
        }
        const result = await postApi<{ accessToken: string }>("/auth/renew");
        if (accessTokenStorage.getAccessToken() === token) {
          accessTokenStorage.setAccessToken(result.accessToken);
        }
        schedule(1000);
      } catch {
        schedule(5000);
      } finally {
        busy = false;
      }
    }
    void check();
    window.addEventListener("online", check);
    document.addEventListener("visibilitychange", check);
    return () => {
      stopped = true;
      window.clearTimeout(timer);
      window.removeEventListener("online", check);
      document.removeEventListener("visibilitychange", check);
    };
  }, [active]);
}
