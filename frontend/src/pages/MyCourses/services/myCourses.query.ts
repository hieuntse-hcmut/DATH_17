import { useQuery, type UseQueryOptions } from '@tanstack/react-query'
import { getMyCourses } from './myCourses.api'
import type { ICourse } from "./myCourses.type"

export const useGetMyCourses = (options?: Omit<UseQueryOptions<ICourse[]>, "queryKey" | "queryFn">) => {
  return useQuery<ICourse[]>({
    queryKey: ['progess-list'],
    queryFn: () => getMyCourses(),
    ...options
  })
}
