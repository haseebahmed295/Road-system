import { useState, type FormEvent } from 'react';
import { Eye, EyeOff, Moon, ShieldCheck, Sun } from 'lucide-react';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import { Tabs, TabsList, TabsTrigger } from '@/components/ui/tabs';
import {
  hasSupabaseConfig,
  signInWithEmail,
  signUpWithEmail,
  type AuthSession,
} from '@/lib/auth';

interface AuthScreenProps {
  darkMode: boolean;
  onToggleDark: () => void;
  onAuthenticated: (session: AuthSession) => void;
}

export function AuthScreen({ darkMode, onToggleDark, onAuthenticated }: AuthScreenProps) {
  const [mode, setMode] = useState<'signin' | 'signup'>('signin');
  const [fullName, setFullName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [info, setInfo] = useState<string | null>(null);

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    setError(null);
    setInfo(null);

    if (!email.trim() || !password.trim()) {
      setError('Please enter both email and password.');
      return;
    }
    if (mode === 'signup' && !fullName.trim()) {
      setError('Please enter your full name.');
      return;
    }

    setSubmitting(true);
    const result =
      mode === 'signup'
        ? await signUpWithEmail(fullName, email, password)
        : await signInWithEmail(email, password);
    setSubmitting(false);

    if (result.error) {
      setError(result.error);
      return;
    }
    if (result.infoMessage) {
      setInfo(result.infoMessage);
      setMode('signin');
      return;
    }
    if (result.session) {
      onAuthenticated(result.session);
    }
  }

  return (
    <div className="grid min-h-screen lg:grid-cols-2 bg-background text-foreground">
      {/* Left Hero Panel (uses rdrps_hero.png + rdrps_logo.png) */}
      <div className="relative hidden lg:flex flex-col justify-between overflow-hidden bg-[#2b2b2b] p-10 text-[#f1efe7]">
        <img
          src="/branding/rdrps_hero.png"
          alt="RaastaCare Road Network"
          className="absolute inset-0 h-full w-full object-cover opacity-55"
        />
        <div className="absolute inset-0 bg-gradient-to-t from-[#171816]/95 via-[#171816]/55 to-[#171816]/75" />

        <div className="relative z-10 flex items-center gap-3">
          <img
            src="/branding/rdrps_logo.png"
            alt="RaastaCare Logo"
            className="h-11 w-11 rounded-xl border border-white/15 bg-[#2b2b2b]/80 p-1 object-contain"
          />
          <div>
            <p className="text-lg font-bold tracking-tight">RaastaCare</p>
            <p className="text-xs text-[#f1efe7]/75">Road Maintenance & Prioritization</p>
          </div>
        </div>

        <div className="relative z-10 max-w-md space-y-4">
          <Badge className="bg-[#d0f04a] text-[#2b2b2b] hover:bg-[#d0f04a] font-semibold">
            Desktop Operations Console
          </Badge>
          <h2 className="text-3xl font-bold leading-tight tracking-tight">
            Transparent risk-based road repair prioritization.
          </h2>
          <p className="text-sm leading-relaxed text-[#f1efe7]/80">
            Verify citizen defect reports, inspect live OpenStreetMap severity clusters, and
            dispatch repair teams from one unified desktop workspace.
          </p>
        </div>

        <div className="relative z-10 flex items-center gap-2 text-xs text-[#f1efe7]/70">
          <ShieldCheck className="h-4 w-4 text-[#d0f04a]" />
          <span>RaastaCare — Road Damage Reporting & Repair Prioritization System</span>
        </div>
      </div>

      {/* Right Auth Form Panel */}
      <div className="relative flex flex-col items-center justify-center p-6 sm:p-10">
        <div className="absolute right-6 top-6">
          <Button variant="outline" size="icon" onClick={onToggleDark} title="Toggle theme">
            {darkMode ? <Sun className="h-4 w-4" /> : <Moon className="h-4 w-4" />}
          </Button>
        </div>

        <div className="w-full max-w-md space-y-6">
          <div className="flex items-center gap-3 lg:hidden">
            <img
              src="/branding/rdrps_logo.png"
              alt="RaastaCare Logo"
              className="h-10 w-10 rounded-xl border object-contain"
            />
            <div>
              <h1 className="text-lg font-bold">RaastaCare</h1>
              <p className="text-xs text-muted-foreground">Desktop Operations Console</p>
            </div>
          </div>

          <Card className="border-border shadow-sm">
            <CardHeader className="space-y-3">
              <div className="flex items-center justify-between">
                <CardTitle className="text-xl font-bold">
                  {mode === 'signin' ? 'Sign in to RaastaCare' : 'Create an account'}
                </CardTitle>
                <Badge variant="secondary">
                  {hasSupabaseConfig ? 'Supabase Auth' : 'Config Required'}
                </Badge>
              </div>
              <CardDescription>
                {mode === 'signin'
                  ? 'Access the priority queue, live map, and repair crew dispatch.'
                  : 'Register a new account to report or manage road defects.'}
              </CardDescription>
              <Tabs
                value={mode}
                onValueChange={(v) => {
                  setMode(v as 'signin' | 'signup');
                  setError(null);
                  setInfo(null);
                }}
              >
                <TabsList className="grid w-full grid-cols-2">
                  <TabsTrigger value="signin">Sign In</TabsTrigger>
                  <TabsTrigger value="signup">Sign Up</TabsTrigger>
                </TabsList>
              </Tabs>
            </CardHeader>

            <CardContent>
              <form onSubmit={handleSubmit} className="space-y-4">
                {mode === 'signup' && (
                  <div className="space-y-1.5">
                    <Label htmlFor="full-name">Full Name</Label>
                    <Input
                      id="full-name"
                      placeholder="e.g., Abdul Mohiz"
                      value={fullName}
                      onChange={(e) => setFullName(e.target.value)}
                    />
                  </div>
                )}

                <div className="space-y-1.5">
                  <Label htmlFor="email">Email</Label>
                  <Input
                    id="email"
                    type="email"
                    placeholder="admin@raastacare.pk"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                  />
                </div>

                <div className="space-y-1.5">
                  <Label htmlFor="password">Password</Label>
                  <div className="relative">
                    <Input
                      id="password"
                      type={showPassword ? 'text' : 'password'}
                      value={password}
                      onChange={(e) => setPassword(e.target.value)}
                      className="pr-10"
                    />
                    <button
                      type="button"
                      onClick={() => setShowPassword((s) => !s)}
                      className="absolute right-2.5 top-2.5 text-muted-foreground hover:text-foreground cursor-pointer"
                      aria-label="Toggle password visibility"
                    >
                      {showPassword ? <EyeOff className="h-4 w-4" /> : <Eye className="h-4 w-4" />}
                    </button>
                  </div>
                </div>

                {error && (
                  <p className="rounded-md border border-destructive/30 bg-destructive/10 px-3 py-2 text-xs text-destructive">
                    {error}
                  </p>
                )}
                {info && (
                  <p className="rounded-md border border-border bg-muted px-3 py-2 text-xs text-foreground">
                    {info}
                  </p>
                )}

                <Button type="submit" className="w-full font-semibold" disabled={submitting}>
                  {submitting
                    ? 'Please wait...'
                    : mode === 'signin'
                      ? 'Sign In'
                      : 'Create Account'}
                </Button>
              </form>
            </CardContent>
          </Card>
        </div>
      </div>
    </div>
  );
}
