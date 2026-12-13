export function getErrorMessage(error: unknown, fallback: string): string {
  const e = error as {
    response?: { data?: { message?: string; error_message?: string } }
    message?: string
  }
  const message = e?.response?.data?.error_message || e?.response?.data?.message || e?.message
  return message && !/^Request failed with status code \d+$/i.test(message) ? message : fallback
}
