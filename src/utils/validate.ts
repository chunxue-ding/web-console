export const EMAIL_RE = /^[^@\s]+@[^@\s]+\.[^@\s]+$/

export function validEmail(v: string): boolean {
  return EMAIL_RE.test(v.trim())
}

export function validPassword(pw: string): boolean {
  return pw.length >= 8
}
