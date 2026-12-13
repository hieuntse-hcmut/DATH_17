import { getApi, patchApi } from "~/config/axiosClient";

export interface IMe {
  id: number
  username: string
  fullName: string
  email: string
  role: string
}

export const getMe = () => getApi<IMe>("/auth/me");

export const updateMyProfile = (payload: Pick<IMe, "fullName" | "email">) =>
  patchApi<IMe>("/auth/me", payload);

export type ChangePasswordPayload = {
  currentPassword: string;
  newPassword: string;
  confirmPassword: string;
};

export const changeMyPassword = (payload: ChangePasswordPayload) =>
  patchApi<void>("/auth/me/password", payload);
