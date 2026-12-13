import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { changeMyPassword, getMe, updateMyProfile, type ChangePasswordPayload, type IMe } from "./me.api";

export const useMe = () =>
    useQuery({
        queryKey: ["me"],
        queryFn: getMe
    })

export const useUpdateMyProfile = () => {
    const queryClient = useQueryClient();
    return useMutation({
        mutationFn: (payload: Pick<IMe, "fullName" | "email">) => updateMyProfile(payload),
        onSuccess: (me) => queryClient.setQueryData(["me"], me),
    });
};

export const useChangeMyPassword = () =>
    useMutation({ mutationFn: (payload: ChangePasswordPayload) => changeMyPassword(payload) });
