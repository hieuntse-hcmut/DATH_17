import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { getUsers, updateUserRole, updateUserStatus } from "./userList.api";
import type { UpdateRolePayload, UpdateUserStatusPayload, UserQueryParams } from "./userList.type";

export const USER_LIST_QUERY_KEY = ["admin-users"] as const;

export const useGetUsers = (params?: UserQueryParams) => {
  return useQuery({
    queryKey: [...USER_LIST_QUERY_KEY, params],
    queryFn: () => getUsers(params),
    placeholderData: (previousData) => previousData,
  });
};

export const useUpdateUserRole = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (payload: UpdateRolePayload) => updateUserRole(payload),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: USER_LIST_QUERY_KEY });
    },
  });
};

export const useUpdateUserStatus = () => {
  const queryClient = useQueryClient();

  return useMutation({
    mutationFn: (payload: UpdateUserStatusPayload) => updateUserStatus(payload),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: USER_LIST_QUERY_KEY });
    },
  });
};
