import type { UserRole } from '@/types/domain';

export interface AuthSession {
  userId: string;
  email: string;
  fullName: string;
  role: UserRole;
  teamId?: string | null;
  accessToken: string;
}

export interface AuthResult {
  session?: AuthSession;
  error?: string;
  infoMessage?: string;
}

const SUPABASE_URL =
  (import.meta.env.VITE_SUPABASE_URL as string | undefined)?.replace(/\/$/, '') ?? '';
const SUPABASE_ANON_KEY = (import.meta.env.VITE_SUPABASE_ANON_KEY as string | undefined) ?? '';

export const hasSupabaseConfig = Boolean(SUPABASE_URL && SUPABASE_ANON_KEY);

const STORAGE_KEY = 'raastacare_desktop_session';

export function loadStoredSession(): AuthSession | null {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    if (!raw) return null;
    return JSON.parse(raw) as AuthSession;
  } catch {
    return null;
  }
}

export function saveStoredSession(session: AuthSession | null): void {
  try {
    if (!session) {
      localStorage.removeItem(STORAGE_KEY);
    } else {
      localStorage.setItem(STORAGE_KEY, JSON.stringify(session));
    }
  } catch {
    // ignore storage errors
  }
}

async function fetchUserProfile(
  userId: string,
  accessToken: string
): Promise<{ full_name?: string; role?: UserRole; team_id?: string | null } | null> {
  if (!userId || !accessToken || !hasSupabaseConfig) return null;
  try {
    const res = await fetch(
      `${SUPABASE_URL}/rest/v1/profiles?id=eq.${encodeURIComponent(userId)}&select=full_name,role,team_id`,
      {
        headers: {
          apikey: SUPABASE_ANON_KEY,
          Authorization: `Bearer ${accessToken}`,
        },
      }
    );
    if (!res.ok) return null;
    const rows = (await res.json()) as Array<{
      full_name?: string;
      role?: UserRole;
      team_id?: string | null;
    }>;
    return rows[0] ?? null;
  } catch {
    return null;
  }
}

export async function signInWithEmail(email: string, password: string): Promise<AuthResult> {
  if (!hasSupabaseConfig) {
    return {
      error:
        'Supabase is not configured. Set VITE_SUPABASE_URL and VITE_SUPABASE_ANON_KEY in web/.env (or Vercel Environment Variables).',
    };
  }

  try {
    const res = await fetch(`${SUPABASE_URL}/auth/v1/token?grant_type=password`, {
      method: 'POST',
      headers: {
        apikey: SUPABASE_ANON_KEY,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ email: email.trim(), password }),
    });

    const body = (await res.json()) as Record<string, unknown>;
    if (!res.ok) {
      const msg = String(
        body.error_description ?? body.msg ?? body.message ?? 'Invalid email or password'
      );
      return { error: msg };
    }

    const accessToken = String(body.access_token ?? '');
    const user = (body.user as Record<string, unknown> | undefined) ?? {};
    const userId = String(user.id ?? '');
    const userEmail = String(user.email ?? email.trim());
    const meta = (user.user_metadata as Record<string, unknown> | undefined) ?? {};

    const profile = await fetchUserProfile(userId, accessToken);
    const resolvedRole: UserRole = profile?.role ?? (meta.role as UserRole) ?? 'citizen';
    const session: AuthSession = {
      userId,
      email: userEmail,
      fullName: profile?.full_name ?? String(meta.full_name ?? userEmail),
      role: resolvedRole,
      teamId: profile?.team_id ?? (resolvedRole === 'crew' ? 't1' : null),
      accessToken,
    };
    saveStoredSession(session);
    return { session };
  } catch {
    return { error: 'Unable to reach Supabase Auth. Check your network and VITE_SUPABASE_URL.' };
  }
}

export async function signUpWithEmail(
  fullName: string,
  email: string,
  password: string
): Promise<AuthResult> {
  if (!hasSupabaseConfig) {
    return {
      error:
        'Supabase is not configured. Set VITE_SUPABASE_URL and VITE_SUPABASE_ANON_KEY in web/.env (or Vercel Environment Variables).',
    };
  }

  try {
    const res = await fetch(`${SUPABASE_URL}/auth/v1/signup`, {
      method: 'POST',
      headers: {
        apikey: SUPABASE_ANON_KEY,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        email: email.trim(),
        password,
        data: { full_name: fullName.trim() },
      }),
    });

    const body = (await res.json()) as Record<string, unknown>;
    if (!res.ok) {
      const msg = String(
        body.msg ?? body.error_description ?? body.message ?? 'Could not create account'
      );
      return { error: msg };
    }

    const accessToken = body.access_token as string | undefined;
    const user = (body.user as Record<string, unknown> | undefined) ?? body;
    if (!accessToken) {
      return {
        infoMessage: 'Account created! Please check your email to confirm, then sign in.',
      };
    }

    const session: AuthSession = {
      userId: String(user.id ?? ''),
      email: email.trim(),
      fullName: fullName.trim(),
      role: 'citizen',
      accessToken,
    };
    saveStoredSession(session);
    return { session };
  } catch {
    return { error: 'Unable to reach Supabase Auth. Check your network and VITE_SUPABASE_URL.' };
  }
}
