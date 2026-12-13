import { useQuery, type UseQueryOptions } from "@tanstack/react-query";

import { getHealth } from "~/services/health.api";


export const useGetHealth = (options?: Omit<UseQueryOptions<string>, "queryKey" | "queryFn">) => {
    return useQuery<string>({
        queryKey: ["health"],
        queryFn: () => getHealth(),
        ...options,
    });
};
