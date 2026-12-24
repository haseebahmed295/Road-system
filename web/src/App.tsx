import { useEffect, useMemo, useState } from 'react';
import {
  AlertTriangle,
  Camera,
  CheckCircle2,
  ClipboardList,
  Clock,
  Crosshair,
  LayoutDashboard,
  LogOut,
  Map as MapIcon,
  MapPin,
  Moon,
  Plus,
  Search,
  Settings2,
  ShieldCheck,
  Sun,
  Truck,
  UserCog,
  Users,
} from 'lucide-react';
import { AuthScreen } from '@/components/AuthScreen';
import { LocationPickerMap } from '@/components/LocationPickerMap';
import { MapView } from '@/components/MapView';
import { Badge } from '@/components/ui/badge';
import { Button } from '@/components/ui/button';
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from '@/components/ui/card';
import {
  Dialog,
  DialogContent,
  DialogDescription,
  DialogFooter,
  DialogHeader,
  DialogTitle,
  DialogTrigger,
} from '@/components/ui/dialog';
import { Input } from '@/components/ui/input';
import { Label } from '@/components/ui/label';
import {
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
} from '@/components/ui/select';
import { Separator } from '@/components/ui/separator';
import {
  Table,
  TableBody,
  TableCell,
  TableHead,
  TableHeader,
  TableRow,
} from '@/components/ui/table';
import { Tabs, TabsContent, TabsList, TabsTrigger } from '@/components/ui/tabs';
import { Textarea } from '@/components/ui/textarea';
import {
  apiFetch,
  DEMO_AREAS,
  DEMO_ASSIGNMENTS,
  DEMO_REPORTS,
  DEMO_TEAMS,
  type ApiConfig,
} from '@/lib/api';
import {
  loadStoredSession,
  saveStoredSession,
  type AuthSession,
} from '@/lib/auth';
import type {
  Area,
  PriorityLevel,
  RepairAssignment,
  RepairTeam,
  ReportCategory,
  ReportStatus,
  RoadReport,
  Severity,
  UserRole,
} from '@/types/domain';

type NavTab = 'overview' | 'reports' | 'map' | 'assignments' | 'areas' | 'users';

interface ManagedUser {
  id: string;
  full_name: string;
  email: string;
  role: UserRole;
  team_id?: string | null;
  is_active: boolean;
  created_at: string;
}

const INITIAL_USERS: ManagedUser[] = [
  {
    id: 'usr-admin',
    full_name: 'CDA Operations Admin',
    email: 'admin@raastacare.pk',
    role: 'admin',
    is_active: true,
    created_at: '2026-12-01',
  },
  {
    id: 'usr-super',
    full_name: 'Zone Supervisor',
    email: 'supervisor@raastacare.pk',
    role: 'supervisor',
    is_active: true,
    created_at: '2026-12-02',
  },
  {
    id: 'usr-crew',
    full_name: 'Alpha Field Crew',
    email: 'crew@raastacare.pk',
    role: 'crew',
    team_id: 't1',
    is_active: true,
    created_at: '2026-12-03',
  },
  {
    id: 'usr-planner',
    full_name: 'Maintenance Planner',
    email: 'planner@raastacare.pk',
    role: 'planner',
    is_active: true,
    created_at: '2026-12-04',
  },
  {
    id: 'usr-citizen',
    full_name: 'RaastaCare Citizen',
    email: 'citizen@raastacare.pk',
    role: 'citizen',
    is_active: true,
    created_at: '2026-12-05',
  },
];

const STATUS_LABEL: Record<ReportStatus, string> = {
  pending_review: 'Pending Review',
  verified: 'Verified',
  assigned: 'Assigned',
  in_progress: 'In Progress',
  completed: 'Completed',
  rejected_duplicate: 'Rejected',
};

const CATEGORY_LABEL: Record<ReportCategory, string> = {
  pothole: 'Pothole',
  crack: 'Crack',
  broken_edge: 'Broken Edge',
  uneven_surface: 'Uneven Surface',
  flooding: 'Flooding',
  signage: 'Signage',
  other: 'Other',
};

function priorityVariant(level: PriorityLevel) {
  return level;
}

function statusVariant(status: ReportStatus) {
  switch (status) {
    case 'completed':
      return 'low' as const;
    case 'in_progress':
    case 'assigned':
      return 'info' as const;
    case 'verified':
      return 'medium' as const;
    case 'rejected_duplicate':
      return 'secondary' as const;
    default:
      return 'outline' as const;
  }
}

export default function App() {
  const [session, setSession] = useState<AuthSession | null>(() => loadStoredSession());
  const [darkMode, setDarkMode] = useState<boolean>(false);
  const [activeNav, setActiveNav] = useState<NavTab>('overview');
  const [reports, setReports] = useState<RoadReport[]>(DEMO_REPORTS);
  const [areas, setAreas] = useState<Area[]>(DEMO_AREAS);
  const [teams, setTeams] = useState<RepairTeam[]>(DEMO_TEAMS);
  const [assignments, setAssignments] = useState<RepairAssignment[]>(DEMO_ASSIGNMENTS);
  const [users, setUsers] = useState<ManagedUser[]>(INITIAL_USERS);
  const [userSearch, setUserSearch] = useState('');
  const [userRoleFilter, setUserRoleFilter] = useState<string>('all');
  const [editingUser, setEditingUser] = useState<ManagedUser | null>(null);
  const [editUserName, setEditUserName] = useState('');
  const [editUserRole, setEditUserRole] = useState<UserRole>('citizen');
  const [editUserTeamId, setEditUserTeamId] = useState<string>('t1');
  const [editUserActive, setEditUserActive] = useState(true);

  useEffect(() => {
    document.documentElement.classList.toggle('dark', darkMode);
  }, [darkMode]);

  const [search, setSearch] = useState('');
  const [statusFilter, setStatusFilter] = useState<string>('all');
  const [priorityFilter, setPriorityFilter] = useState<string>('all');
  const [selectedReport, setSelectedReport] = useState<RoadReport | null>(DEMO_REPORTS[0]);

  // Dialogs
  const [newReportOpen, setNewReportOpen] = useState(false);
  const [apiDialogOpen, setApiDialogOpen] = useState(false);
  const [verifyTarget, setVerifyTarget] = useState<RoadReport | null>(null);
  const [verifySeverity, setVerifySeverity] = useState<Severity>('high');
  const [verifyRemarks, setVerifyRemarks] = useState('');
  const [assignTarget, setAssignTarget] = useState<RoadReport | null>(null);
  const [selectedTeamId, setSelectedTeamId] = useState<string>(DEMO_TEAMS[0].id);
  const [targetDate, setTargetDate] = useState<string>('2026-12-28');
  const [completeTarget, setCompleteTarget] = useState<RepairAssignment | null>(null);
  const [completionNotes, setCompletionNotes] = useState('');
  const [completionPhotoUrl, setCompletionPhotoUrl] = useState<string | null>(null);
  const [completionPhotoName, setCompletionPhotoName] = useState<string | null>(null);
  const [completionError, setCompletionError] = useState<string | null>(null);

  // Detail inspection dialogs
  const [detailReport, setDetailReport] = useState<RoadReport | null>(null);
  const [detailAssignment, setDetailAssignment] = useState<RepairAssignment | null>(null);
  const [detailTeam, setDetailTeam] = useState<RepairTeam | null>(null);
  const [detailArea, setDetailArea] = useState<Area | null>(null);

  // Map filters
  const [mapSearch, setMapSearch] = useState('');
  const [mapStatusFilter, setMapStatusFilter] = useState<string>('all');
  const [mapPriorityFilter, setMapPriorityFilter] = useState<string>('all');
  const [mapCategoryFilter, setMapCategoryFilter] = useState<string>('all');

  // API connection config
  const [apiConfig, setApiConfig] = useState<ApiConfig>({
    baseUrl: import.meta.env.VITE_API_URL || '/api/v1',
    token: '',
  });
  const [connectionMode, setConnectionMode] = useState<'demo' | 'live'>('demo');
  const [syncMessage, setSyncMessage] = useState<string | null>(null);

  // New report form state
  const [newRoadName, setNewRoadName] = useState('');
  const [newAreaId, setNewAreaId] = useState(DEMO_AREAS[0].id);
  const [newCategory, setNewCategory] = useState<ReportCategory>('pothole');
  const [newSeverity, setNewSeverity] = useState<Severity>('high');
  const [newSafetyRisk, setNewSafetyRisk] = useState<number>(3);
  const [newLat, setNewLat] = useState<number>(33.6844);
  const [newLng, setNewLng] = useState<number>(73.0479);
  const [newPhotoName, setNewPhotoName] = useState<string | null>(null);
  const [newPhotoUrl, setNewPhotoUrl] = useState<string | null>(null);
  const [newReportError, setNewReportError] = useState<string | null>(null);
  const [newDescription, setNewDescription] = useState('');

  const filteredReports = useMemo(() => {
    return reports.filter((r) => {
      if (statusFilter !== 'all' && r.status !== statusFilter) return false;
      if (priorityFilter !== 'all' && r.priority_level !== priorityFilter) return false;
      if (search.trim()) {
        const q = search.toLowerCase();
        return (
          r.road_name.toLowerCase().includes(q) ||
          r.area_name.toLowerCase().includes(q) ||
          r.id.toLowerCase().includes(q) ||
          r.category.toLowerCase().includes(q)
        );
      }
      return true;
    });
  }, [reports, statusFilter, priorityFilter, search]);

  const filteredMapReports = useMemo(() => {
    return reports.filter((r) => {
      if (mapStatusFilter !== 'all' && r.status !== mapStatusFilter) return false;
      if (mapPriorityFilter !== 'all' && r.priority_level !== mapPriorityFilter) return false;
      if (mapCategoryFilter !== 'all' && r.category !== mapCategoryFilter) return false;
      if (mapSearch.trim()) {
        const q = mapSearch.toLowerCase();
        return (
          r.road_name.toLowerCase().includes(q) ||
          r.area_name.toLowerCase().includes(q) ||
          r.id.toLowerCase().includes(q) ||
          r.category.toLowerCase().includes(q)
        );
      }
      return true;
    });
  }, [reports, mapStatusFilter, mapPriorityFilter, mapCategoryFilter, mapSearch]);

  const visibleAssignments = useMemo(() => {
    if (session?.role === 'crew') {
      const crewTeamId = session.teamId ?? 't1';
      return assignments.filter((a) => a.team_id === crewTeamId);
    }
    return assignments;
  }, [assignments, session]);

  const kpis = useMemo(() => {
    const total = reports.length;
    const criticalOrHigh = reports.filter(
      (r) => r.priority_level === 'critical' || r.priority_level === 'high'
    ).length;
    const activeWork = visibleAssignments.filter((a) => a.status !== 'completed').length;
    const completed = reports.filter((r) => r.status === 'completed').length;
    const delayed = visibleAssignments.filter((a) => a.is_delayed && a.status !== 'completed').length;
    return { total, criticalOrHigh, activeWork, completed, delayed };
  }, [reports, visibleAssignments]);

  async function handleConnectLive() {
    try {
      setSyncMessage('Connecting to backend...');
      const [areasRes, reportsRes, teamsRes] = await Promise.all([
        apiFetch<{ data: Area[] }>('/areas', apiConfig),
        apiFetch<{ data: RoadReport[] }>('/reports?limit=50', apiConfig),
        apiFetch<{ data: RepairTeam[] }>('/teams', apiConfig),
      ]);
      if (areasRes.data?.length) setAreas(areasRes.data);
      if (reportsRes.data?.length) {
        setReports(reportsRes.data);
        setSelectedReport(reportsRes.data[0]);
      }
      if (teamsRes.data?.length) setTeams(teamsRes.data);
      setConnectionMode('live');
      setSyncMessage('Connected to live RaastaCare API.');
      setApiDialogOpen(false);
    } catch (err) {
      setSyncMessage(err instanceof Error ? err.message : 'Failed to connect to API');
    }
  }

  function openVerifyDialog(report: RoadReport) {
    setVerifyTarget(report);
    setVerifySeverity(report.reporter_severity);
    setVerifyRemarks('');
  }

  function handleConfirmVerify() {
    if (!verifyTarget) return;
    setReports((prev) =>
      prev.map((r) =>
        r.id === verifyTarget.id
          ? {
              ...r,
              status: 'verified',
              verified_severity: verifySeverity,
              priority_level: verifySeverity,
            }
          : r
      )
    );
    setVerifyTarget(null);
  }

  function handleAssignTeam() {
    if (!assignTarget) return;
    const team = teams.find((t) => t.id === selectedTeamId);
    if (!team) return;

    setReports((prev) =>
      prev.map((r) =>
        r.id === assignTarget.id
          ? { ...r, status: 'assigned', assigned_team: team.team_name }
          : r
      )
    );
    setAssignments((prev) => [
      {
        id: `WO-${Math.floor(310 + Math.random() * 600)}`,
        report_id: assignTarget.id,
        road_name: assignTarget.road_name,
        area_name: assignTarget.area_name,
        team_id: team.id,
        team_name: team.team_name,
        status: 'assigned',
        priority_level: assignTarget.priority_level,
        target_date: targetDate,
        is_delayed: false,
        notes: 'Dispatched from desktop operations console.',
        report_photo_url: assignTarget.photo_url,
      },
      ...prev,
    ]);
    setAssignTarget(null);
  }

  function handleAdvanceAssignment(assignment: RepairAssignment) {
    if (assignment.status === 'assigned') {
      setAssignments((prev) =>
        prev.map((a) => (a.id === assignment.id ? { ...a, status: 'in_progress' } : a))
      );
      setReports((prev) =>
        prev.map((r) => (r.id === assignment.report_id ? { ...r, status: 'in_progress' } : r))
      );
    } else if (assignment.status === 'in_progress') {
      setCompleteTarget(assignment);
      setCompletionNotes('');
      setCompletionPhotoUrl(null);
      setCompletionPhotoName(null);
      setCompletionError(null);
    }
  }

  function handleConfirmCompletion() {
    if (!completeTarget) return;
    if (completionNotes.trim().length < 10) {
      setCompletionError('Please enter detailed repair completion notes (at least 10 characters).');
      return;
    }
    if (!completionPhotoUrl) {
      setCompletionError('After-repair proof photo is required before marking completed.');
      return;
    }
    setAssignments((prev) =>
      prev.map((a) =>
        a.id === completeTarget.id
          ? {
              ...a,
              status: 'completed',
              completion_notes: completionNotes.trim(),
              completion_photo_url: completionPhotoUrl,
            }
          : a
      )
    );
    setReports((prev) =>
      prev.map((r) =>
        r.id === completeTarget.report_id
          ? {
              ...r,
              status: 'completed',
              completion_notes: completionNotes.trim(),
              completion_photo_url: completionPhotoUrl,
            }
          : r
      )
    );
    setCompleteTarget(null);
  }

  function handleCreateReport() {
    if (!newRoadName.trim() || !newDescription.trim()) {
      setNewReportError('Road name and description are required.');
      return;
    }
    if (!newPhotoUrl) {
      setNewReportError('Photo evidence of the road defect is required.');
      return;
    }
    const area = areas.find((a) => a.id === newAreaId) ?? areas[0];
    const scoreMap: Record<Severity, number> = {
      low: 35,
      medium: 60,
      high: 80,
      critical: 95,
    };
    const created: RoadReport = {
      id: `RDR-2026-${Math.floor(210 + Math.random() * 700)}`,
      area_id: area.id,
      area_name: area.name,
      road_name: newRoadName.trim(),
      category: newCategory,
      reporter_severity: newSeverity,
      verified_severity: null,
      safety_risk_level: newSafetyRisk,
      priority_score: scoreMap[newSeverity],
      priority_level: newSeverity,
      status: 'pending_review',
      description: newDescription.trim(),
      latitude: newLat,
      longitude: newLng,
      created_at: new Date().toISOString(),
      reporter_name: session?.fullName ?? 'Citizen Reporter',
      photo_url: newPhotoUrl,
    };
    setReports((prev) => [created, ...prev]);
    setSelectedReport(created);
    setNewRoadName('');
    setNewDescription('');
    setNewPhotoName(null);
    setNewPhotoUrl(null);
    setNewReportError(null);
    setNewReportOpen(false);
  }

  const role = session?.role ?? 'citizen';
  const canVerify = role === 'admin' || role === 'supervisor';
  const canAssign = role === 'admin' || role === 'supervisor';
  const canAdvanceWork = role === 'admin' || role === 'supervisor' || role === 'crew';

  const commonNavItems: {
    id: NavTab;
    label: string;
    icon: React.ComponentType<{ className?: string }>;
  }[] = [
    { id: 'overview', label: 'Overview', icon: LayoutDashboard },
    { id: 'map', label: 'Live Map', icon: MapIcon },
  ];

  const specificNavItems: {
    id: NavTab;
    label: string;
    icon: React.ComponentType<{ className?: string }>;
  }[] = useMemo(() => {
    switch (role) {
      case 'citizen':
        return [{ id: 'reports', label: 'My Reports', icon: ClipboardList }];
      case 'admin':
        return [
          { id: 'reports', label: 'Priority Queue', icon: ClipboardList },
          { id: 'assignments', label: 'Dispatch & Teams', icon: Truck },
          { id: 'areas', label: 'Areas & Weights', icon: MapPin },
          { id: 'users', label: 'User Accounts', icon: Users },
        ];
      case 'supervisor':
        return [
          { id: 'reports', label: 'Priority Queue', icon: ClipboardList },
          { id: 'assignments', label: 'Dispatch & Teams', icon: Truck },
        ];
      case 'crew':
        return [{ id: 'assignments', label: 'Field Crew Tasks', icon: Truck }];
      case 'planner':
        return [
          { id: 'reports', label: 'Priority Queue', icon: ClipboardList },
          { id: 'areas', label: 'Areas & Analytics', icon: MapPin },
        ];
    }
  }, [role]);

  const navItems = [...commonNavItems, ...specificNavItems];

  useEffect(() => {
    const allowedIds = new Set(navItems.map((n) => n.id));
    if (!allowedIds.has(activeNav)) {
      setActiveNav('overview');
    }
  }, [role, activeNav, navItems]);

  if (!session) {
    return (
      <AuthScreen
        darkMode={darkMode}
        onToggleDark={() => setDarkMode((d) => !d)}
        onAuthenticated={(newSession) => {
          setSession(newSession);
          if (newSession.accessToken) {
            setApiConfig((c) => ({ ...c, token: newSession.accessToken }));
          }
        }}
      />
    );
  }

  return (
    <div className="flex min-h-screen bg-background text-foreground">
      {/* Desktop Sidebar — Mobile Graphite (#2B2B2B) + Lime (#D0F04A) */}
      <aside className="hidden w-64 flex-col border-r border-white/10 bg-[#2b2b2b] text-[#f1efe7] md:flex">
        <div className="flex h-16 items-center gap-3 border-b border-white/10 px-5">
          <img
            src="/branding/rdrps_logo.png"
            alt="RaastaCare Logo"
            className="h-9 w-9 rounded-lg border border-white/15 bg-black/20 p-0.5 object-contain"
          />
          <div>
            <p className="text-sm font-bold leading-tight text-[#f1efe7]">RaastaCare</p>
            <p className="text-xs text-[#f1efe7]/70">Operations Console</p>
          </div>
        </div>

        <nav className="flex-1 space-y-5 p-3">
          <div>
            <p className="px-3 pb-1.5 text-[11px] font-semibold uppercase tracking-wider text-[#f1efe7]/50">
              Common Views
            </p>
            <div className="space-y-1">
              {commonNavItems.map((item) => {
                const Icon = item.icon;
                const active = activeNav === item.id;
                return (
                  <button
                    key={item.id}
                    type="button"
                    onClick={() => setActiveNav(item.id)}
                    className={`flex w-full items-center gap-2.5 rounded-lg px-3 py-2.5 text-sm font-semibold transition-colors cursor-pointer ${
                      active
                        ? 'bg-[#d0f04a] text-[#2b2b2b]'
                        : 'text-[#f1efe7]/80 hover:bg-white/10 hover:text-[#f1efe7]'
                    }`}
                  >
                    <Icon className="h-4 w-4" />
                    {item.label}
                  </button>
                );
              })}
            </div>
          </div>

          <Separator className="bg-white/10" />

          <div>
            <p className="px-3 pb-1.5 text-[11px] font-semibold uppercase tracking-wider text-[#f1efe7]/50">
              Specific Views ({session.role})
            </p>
            <div className="space-y-1">
              {specificNavItems.map((item) => {
                const Icon = item.icon;
                const active = activeNav === item.id;
                return (
                  <button
                    key={item.id}
                    type="button"
                    onClick={() => setActiveNav(item.id)}
                    className={`flex w-full items-center gap-2.5 rounded-lg px-3 py-2.5 text-sm font-semibold transition-colors cursor-pointer ${
                      active
                        ? 'bg-[#d0f04a] text-[#2b2b2b]'
                        : 'text-[#f1efe7]/80 hover:bg-white/10 hover:text-[#f1efe7]'
                    }`}
                  >
                    <Icon className="h-4 w-4" />
                    {item.label}
                  </button>
                );
              })}
            </div>
          </div>
        </nav>

        <div className="border-t border-white/10 p-4 space-y-3">
          <div className="rounded-lg bg-white/5 p-2.5">
            <p className="truncate text-xs font-semibold text-[#f1efe7]">{session.fullName}</p>
            <div className="mt-1 flex items-center justify-between text-[11px] text-[#f1efe7]/70">
              <span className="capitalize">{session.role}</span>
              <Badge className="bg-[#d0f04a]/20 text-[#d0f04a] border-[#d0f04a]/30">
                {connectionMode === 'live' ? 'Live API' : 'Demo'}
              </Badge>
            </div>
          </div>
          <div className="flex gap-2">
            <Button
              variant="outline"
              size="sm"
              className="flex-1 border-white/20 bg-transparent text-[#f1efe7] hover:bg-white/10 hover:text-[#f1efe7]"
              onClick={() => setApiDialogOpen(true)}
            >
              <Settings2 className="h-3.5 w-3.5" />
              API
            </Button>
            <Button
              variant="outline"
              size="sm"
              className="border-white/20 bg-transparent text-[#f1efe7] hover:bg-white/10 hover:text-[#f1efe7]"
              onClick={() => {
                saveStoredSession(null);
                setSession(null);
              }}
              title="Sign Out"
            >
              <LogOut className="h-3.5 w-3.5" />
            </Button>
          </div>
        </div>
      </aside>

      {/* Main Content */}
      <div className="flex flex-1 flex-col">
        <header className="flex h-16 items-center justify-between border-b bg-card px-6">
          <div>
            <h1 className="text-lg font-bold tracking-tight">
              {navItems.find((n) => n.id === activeNav)?.label}
            </h1>
            <p className="text-xs text-muted-foreground">
              Road Damage Reporting & Repair Prioritization Console
            </p>
          </div>

          <div className="flex items-center gap-2.5">
            <Button
              variant="outline"
              size="icon"
              onClick={() => setDarkMode((d) => !d)}
              title="Toggle light/dark theme"
            >
              {darkMode ? <Sun className="h-4 w-4" /> : <Moon className="h-4 w-4" />}
            </Button>
            <Dialog open={newReportOpen} onOpenChange={setNewReportOpen}>
              <DialogTrigger asChild>
                <Button size="sm">
                  <Plus className="h-4 w-4" />
                  New Report
                </Button>
              </DialogTrigger>
              <DialogContent className="max-w-2xl max-h-[90vh] overflow-y-auto">
                <DialogHeader>
                  <DialogTitle>Submit Road Defect Report</DialogTitle>
                  <DialogDescription>
                    Pin the exact location on the map, set severity & safety risk, and attach photo evidence.
                  </DialogDescription>
                </DialogHeader>
                <div className="grid gap-3 py-2">
                  <div className="space-y-1.5">
                    <div className="flex items-center justify-between">
                      <Label>Pin Defect Location (Click or Drag Pin)</Label>
                      <Button
                        type="button"
                        variant="outline"
                        size="sm"
                        onClick={() => {
                          if (!navigator.geolocation) return;
                          navigator.geolocation.getCurrentPosition((pos) => {
                            setNewLat(Number(pos.coords.latitude.toFixed(5)));
                            setNewLng(Number(pos.coords.longitude.toFixed(5)));
                          });
                        }}
                      >
                        <Crosshair className="h-3.5 w-3.5" />
                        Use GPS
                      </Button>
                    </div>
                    <LocationPickerMap
                      latitude={newLat}
                      longitude={newLng}
                      onChange={(lat, lng) => {
                        setNewLat(lat);
                        setNewLng(lng);
                      }}
                    />
                    <p className="text-[11px] font-mono text-muted-foreground">
                      Lat: {newLat.toFixed(5)} · Lng: {newLng.toFixed(5)}
                    </p>
                  </div>

                  <div className="grid gap-1.5">
                    <Label htmlFor="road-name">Road Name</Label>
                    <Input
                      id="road-name"
                      placeholder="e.g., Jinnah Avenue near Sector F-7"
                      value={newRoadName}
                      onChange={(e) => setNewRoadName(e.target.value)}
                    />
                  </div>
                  <div className="grid grid-cols-2 gap-3">
                    <div className="grid gap-1.5">
                      <Label>Area / Sector</Label>
                      <Select value={newAreaId} onValueChange={setNewAreaId}>
                        <SelectTrigger>
                          <SelectValue />
                        </SelectTrigger>
                        <SelectContent>
                          {areas.map((a) => (
                            <SelectItem key={a.id} value={a.id}>
                              {a.name}
                            </SelectItem>
                          ))}
                        </SelectContent>
                      </Select>
                    </div>
                    <div className="grid gap-1.5">
                      <Label>Category</Label>
                      <Select
                        value={newCategory}
                        onValueChange={(v) => setNewCategory(v as ReportCategory)}
                      >
                        <SelectTrigger>
                          <SelectValue />
                        </SelectTrigger>
                        <SelectContent>
                          {Object.entries(CATEGORY_LABEL).map(([k, label]) => (
                            <SelectItem key={k} value={k}>
                              {label}
                            </SelectItem>
                          ))}
                        </SelectContent>
                      </Select>
                    </div>
                  </div>
                  <div className="grid grid-cols-2 gap-3">
                    <div className="grid gap-1.5">
                      <Label>Severity</Label>
                      <Select
                        value={newSeverity}
                        onValueChange={(v) => setNewSeverity(v as Severity)}
                      >
                        <SelectTrigger>
                          <SelectValue />
                        </SelectTrigger>
                        <SelectContent>
                          <SelectItem value="low">Low</SelectItem>
                          <SelectItem value="medium">Medium</SelectItem>
                          <SelectItem value="high">High</SelectItem>
                          <SelectItem value="critical">Critical</SelectItem>
                        </SelectContent>
                      </Select>
                    </div>
                    <div className="grid gap-1.5">
                      <Label>Safety Risk Level (1–5)</Label>
                      <Select
                        value={String(newSafetyRisk)}
                        onValueChange={(v) => setNewSafetyRisk(Number(v))}
                      >
                        <SelectTrigger>
                          <SelectValue />
                        </SelectTrigger>
                        <SelectContent>
                          <SelectItem value="1">1 — Minimal</SelectItem>
                          <SelectItem value="2">2 — Low</SelectItem>
                          <SelectItem value="3">3 — Moderate</SelectItem>
                          <SelectItem value="4">4 — High Hazard</SelectItem>
                          <SelectItem value="5">5 — Critical Hazard</SelectItem>
                        </SelectContent>
                      </Select>
                    </div>
                  </div>
                  <div className="grid gap-1.5">
                    <Label htmlFor="photo-upload">Photo Evidence (Required)</Label>
                    <label
                      htmlFor="photo-upload"
                      className="flex cursor-pointer items-center justify-between rounded-md border border-dashed border-input bg-muted/40 px-3 py-2 text-xs text-muted-foreground hover:bg-muted/70"
                    >
                      <span className="flex items-center gap-2">
                        <Camera className="h-4 w-4" />
                        {newPhotoName ?? 'Click to attach defect photo (.jpg, .png) — required'}
                      </span>
                      <span className="font-medium text-foreground">Browse</span>
                    </label>
                    <input
                      id="photo-upload"
                      type="file"
                      accept="image/*"
                      className="hidden"
                      onChange={(e) => {
                        const file = e.target.files?.[0];
                        if (file) {
                          setNewPhotoName(file.name);
                          setNewPhotoUrl(URL.createObjectURL(file));
                          setNewReportError(null);
                        }
                      }}
                    />
                    {newPhotoUrl && (
                      <img
                        src={newPhotoUrl}
                        alt="Defect preview"
                        className="mt-1 h-32 w-full rounded-lg border object-cover"
                      />
                    )}
                  </div>
                  <div className="grid gap-1.5">
                    <Label htmlFor="desc">Description</Label>
                    <Textarea
                      id="desc"
                      placeholder="Describe defect dimensions, lane impact, and safety risk..."
                      value={newDescription}
                      onChange={(e) => {
                        setNewDescription(e.target.value);
                        setNewReportError(null);
                      }}
                    />
                  </div>
                  {newReportError && (
                    <p className="rounded-md border border-destructive/30 bg-destructive/10 px-3 py-2 text-xs text-destructive">
                      {newReportError}
                    </p>
                  )}
                </div>
                <DialogFooter>
                  <Button variant="outline" onClick={() => setNewReportOpen(false)}>
                    Cancel
                  </Button>
                  <Button onClick={handleCreateReport}>Submit Report</Button>
                </DialogFooter>
              </DialogContent>
            </Dialog>
          </div>
        </header>

        <main className="flex-1 space-y-6 p-6">
          {/* OVERVIEW */}
          {activeNav === 'overview' && (
            <>
              {/* Branded Hero Banner (uses rdrps_hero.png + rdrps_logo.png) */}
              <div className="relative overflow-hidden rounded-2xl border bg-[#2b2b2b] text-[#f1efe7]">
                <img
                  src="/branding/rdrps_hero.png"
                  alt="RaastaCare Operations"
                  className="absolute inset-0 h-full w-full object-cover opacity-35"
                />
                <div className="relative z-10 flex flex-col justify-between gap-4 bg-gradient-to-r from-[#171816]/90 via-[#171816]/70 to-transparent p-6 sm:flex-row sm:items-center">
                  <div className="flex items-center gap-4">
                    <img
                      src="/branding/rdrps_logo.png"
                      alt="RaastaCare"
                      className="h-12 w-12 rounded-xl border border-white/15 bg-black/30 p-1 object-contain"
                    />
                    <div>
                      <p className="text-xs font-semibold uppercase tracking-wider text-[#d0f04a]">
                        Welcome back, {session.fullName}
                      </p>
                      <h2 className="text-xl font-bold tracking-tight">
                        RaastaCare Operations Console
                      </h2>
                      <p className="text-xs text-[#f1efe7]/75">
                        {kpis.criticalOrHigh} critical/high defects awaiting action across {areas.length} zones
                      </p>
                    </div>
                  </div>
                  <div className="flex gap-2">
                    <Button size="sm" onClick={() => setActiveNav('map')}>
                      <MapIcon className="h-4 w-4" />
                      Open Live Map
                    </Button>
                    <Button
                      size="sm"
                      variant="outline"
                      className="border-white/25 bg-black/25 text-[#f1efe7] hover:bg-white/15 hover:text-[#f1efe7]"
                      onClick={() => setActiveNav('reports')}
                    >
                      Priority Queue
                    </Button>
                  </div>
                </div>
              </div>

              <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
                <Card
                  className="cursor-pointer transition-colors hover:border-foreground/30 hover:bg-muted/30"
                  onClick={() => {
                    setStatusFilter('all');
                    setPriorityFilter('all');
                    setActiveNav('reports');
                  }}
                >
                  <CardHeader className="flex flex-row items-center justify-between pb-2">
                    <CardTitle className="text-sm font-medium text-muted-foreground">
                      Total Reports
                    </CardTitle>
                    <ClipboardList className="h-4 w-4 text-muted-foreground" />
                  </CardHeader>
                  <CardContent>
                    <div className="text-2xl font-bold">{kpis.total}</div>
                    <p className="text-xs text-muted-foreground">Across {areas.length} monitored zones</p>
                  </CardContent>
                </Card>

                <Card
                  className="cursor-pointer transition-colors hover:border-foreground/30 hover:bg-muted/30"
                  onClick={() => {
                    setStatusFilter('all');
                    setPriorityFilter('critical');
                    setActiveNav('reports');
                  }}
                >
                  <CardHeader className="flex flex-row items-center justify-between pb-2">
                    <CardTitle className="text-sm font-medium text-muted-foreground">
                      Critical & High Priority
                    </CardTitle>
                    <AlertTriangle className="h-4 w-4 text-red-600" />
                  </CardHeader>
                  <CardContent>
                    <div className="text-2xl font-bold">{kpis.criticalOrHigh}</div>
                    <p className="text-xs text-muted-foreground">Require rapid crew dispatch</p>
                  </CardContent>
                </Card>

                <Card
                  className="cursor-pointer transition-colors hover:border-foreground/30 hover:bg-muted/30"
                  onClick={() => setActiveNav('assignments')}
                >
                  <CardHeader className="flex flex-row items-center justify-between pb-2">
                    <CardTitle className="text-sm font-medium text-muted-foreground">
                      Active Work Orders
                    </CardTitle>
                    <Clock className="h-4 w-4 text-sky-600" />
                  </CardHeader>
                  <CardContent>
                    <div className="text-2xl font-bold">{kpis.activeWork}</div>
                    <p className="text-xs text-muted-foreground">
                      {kpis.delayed} delayed past target date
                    </p>
                  </CardContent>
                </Card>

                <Card
                  className="cursor-pointer transition-colors hover:border-foreground/30 hover:bg-muted/30"
                  onClick={() => {
                    setStatusFilter('completed');
                    setPriorityFilter('all');
                    setActiveNav('reports');
                  }}
                >
                  <CardHeader className="flex flex-row items-center justify-between pb-2">
                    <CardTitle className="text-sm font-medium text-muted-foreground">
                      Completed Repairs
                    </CardTitle>
                    <CheckCircle2 className="h-4 w-4 text-emerald-600" />
                  </CardHeader>
                  <CardContent>
                    <div className="text-2xl font-bold">{kpis.completed}</div>
                    <p className="text-xs text-muted-foreground">Verified & closed</p>
                  </CardContent>
                </Card>
              </div>

              <div className="grid gap-6 lg:grid-cols-3">
                <Card className="lg:col-span-2">
                  <CardHeader className="flex flex-row items-center justify-between">
                    <div>
                      <CardTitle>Top Priority Queue</CardTitle>
                      <CardDescription>Ranked by composite severity, traffic, and safety score</CardDescription>
                    </div>
                    <Button variant="outline" size="sm" onClick={() => setActiveNav('reports')}>
                      View All
                    </Button>
                  </CardHeader>
                  <CardContent>
                    <Table>
                      <TableHeader>
                        <TableRow>
                          <TableHead>ID</TableHead>
                          <TableHead>Road & Area</TableHead>
                          <TableHead>Score</TableHead>
                          <TableHead>Status</TableHead>
                        </TableRow>
                      </TableHeader>
                      <TableBody>
                        {[...reports]
                          .sort((a, b) => b.priority_score - a.priority_score)
                          .slice(0, 5)
                          .map((r) => (
                            <TableRow
                              key={r.id}
                              className="cursor-pointer"
                              onClick={() => setDetailReport(r)}
                            >
                              <TableCell className="font-mono text-xs">{r.id}</TableCell>
                              <TableCell>
                                <div className="font-medium">{r.road_name}</div>
                                <div className="text-xs text-muted-foreground">{r.area_name}</div>
                              </TableCell>
                              <TableCell>
                                <Badge variant={priorityVariant(r.priority_level)}>
                                  {r.priority_score} · {r.priority_level}
                                </Badge>
                              </TableCell>
                              <TableCell>
                                <Badge variant={statusVariant(r.status)}>
                                  {STATUS_LABEL[r.status]}
                                </Badge>
                              </TableCell>
                            </TableRow>
                          ))}
                      </TableBody>
                    </Table>
                  </CardContent>
                </Card>

                <Card>
                  <CardHeader>
                    <CardTitle>Repair Teams</CardTitle>
                    <CardDescription>Current crew availability</CardDescription>
                  </CardHeader>
                  <CardContent className="space-y-3">
                    {teams.map((t) => (
                      <div
                        key={t.id}
                        role="button"
                        tabIndex={0}
                        onClick={() => setDetailTeam(t)}
                        onKeyDown={(e) => e.key === 'Enter' && setDetailTeam(t)}
                        className="flex cursor-pointer items-center justify-between rounded-lg border p-3 transition-colors hover:border-foreground/30 hover:bg-muted/40"
                      >
                        <div>
                          <p className="text-sm font-medium">{t.team_name}</p>
                          <p className="text-xs text-muted-foreground">{t.specialization}</p>
                        </div>
                        <Badge variant={t.is_active ? 'low' : 'secondary'}>
                          {t.is_active ? 'Active' : 'Offline'}
                        </Badge>
                      </div>
                    ))}
                  </CardContent>
                </Card>
              </div>
            </>
          )}

          {/* REPORTS & PRIORITY QUEUE */}
          {activeNav === 'reports' && (
            <Card>
              <CardHeader>
                <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
                  <div>
                    <CardTitle>Road Defect Reports</CardTitle>
                    <CardDescription>Verify citizen reports and dispatch repair teams</CardDescription>
                  </div>
                  <div className="flex flex-wrap items-center gap-2">
                    <div className="relative w-56">
                      <Search className="absolute left-2.5 top-2.5 h-4 w-4 text-muted-foreground" />
                      <Input
                        placeholder="Search road, area, ID..."
                        className="pl-8"
                        value={search}
                        onChange={(e) => setSearch(e.target.value)}
                      />
                    </div>
                    <Select value={statusFilter} onValueChange={setStatusFilter}>
                      <SelectTrigger className="w-40">
                        <SelectValue placeholder="Status" />
                      </SelectTrigger>
                      <SelectContent>
                        <SelectItem value="all">All Statuses</SelectItem>
                        {Object.entries(STATUS_LABEL).map(([k, label]) => (
                          <SelectItem key={k} value={k}>
                            {label}
                          </SelectItem>
                        ))}
                      </SelectContent>
                    </Select>
                    <Select value={priorityFilter} onValueChange={setPriorityFilter}>
                      <SelectTrigger className="w-36">
                        <SelectValue placeholder="Priority" />
                      </SelectTrigger>
                      <SelectContent>
                        <SelectItem value="all">All Priorities</SelectItem>
                        <SelectItem value="critical">Critical</SelectItem>
                        <SelectItem value="high">High</SelectItem>
                        <SelectItem value="medium">Medium</SelectItem>
                        <SelectItem value="low">Low</SelectItem>
                      </SelectContent>
                    </Select>
                  </div>
                </div>
              </CardHeader>
              <CardContent>
                <Table>
                  <TableHeader>
                    <TableRow>
                      <TableHead>ID</TableHead>
                      <TableHead>Road & Area</TableHead>
                      <TableHead>Category</TableHead>
                      <TableHead>Priority</TableHead>
                      <TableHead>Status</TableHead>
                      <TableHead className="text-right">Actions</TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {filteredReports.map((r) => (
                      <TableRow
                        key={r.id}
                        className="cursor-pointer"
                        onClick={() => setDetailReport(r)}
                      >
                        <TableCell className="font-mono text-xs">{r.id}</TableCell>
                        <TableCell>
                          <div className="font-medium">{r.road_name}</div>
                          <div className="text-xs text-muted-foreground">{r.area_name}</div>
                        </TableCell>
                        <TableCell>{CATEGORY_LABEL[r.category]}</TableCell>
                        <TableCell>
                          <Badge variant={priorityVariant(r.priority_level)}>
                            {r.priority_score} · {r.priority_level}
                          </Badge>
                        </TableCell>
                        <TableCell>
                          <Badge variant={statusVariant(r.status)}>{STATUS_LABEL[r.status]}</Badge>
                        </TableCell>
                        <TableCell className="text-right" onClick={(e) => e.stopPropagation()}>
                          <div className="flex justify-end gap-2">
                            {canVerify && r.status === 'pending_review' && (
                              <Button
                                size="sm"
                                variant="outline"
                                onClick={() => openVerifyDialog(r)}
                              >
                                <ShieldCheck className="h-3.5 w-3.5" />
                                Verify
                              </Button>
                            )}
                            {canAssign && r.status === 'verified' && (
                              <Button size="sm" onClick={() => setAssignTarget(r)}>
                                <Truck className="h-3.5 w-3.5" />
                                Assign
                              </Button>
                            )}
                            <Button
                              size="sm"
                              variant="ghost"
                              onClick={() => {
                                setSelectedReport(r);
                                setActiveNav('map');
                              }}
                            >
                              Locate
                            </Button>
                          </div>
                        </TableCell>
                      </TableRow>
                    ))}
                  </TableBody>
                </Table>
              </CardContent>
            </Card>
          )}

          {/* LIVE MAP */}
          {activeNav === 'map' && (
            <div className="space-y-4">
              <Card>
                <CardContent className="flex flex-wrap items-center gap-2.5 p-4">
                  <div className="relative min-w-[220px] flex-1">
                    <Search className="absolute left-2.5 top-2.5 h-4 w-4 text-muted-foreground" />
                    <Input
                      placeholder="Search map by road, area, or report ID..."
                      className="pl-8"
                      value={mapSearch}
                      onChange={(e) => setMapSearch(e.target.value)}
                    />
                  </div>
                  <Select value={mapPriorityFilter} onValueChange={setMapPriorityFilter}>
                    <SelectTrigger className="w-36">
                      <SelectValue placeholder="Priority" />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="all">All Priorities</SelectItem>
                      <SelectItem value="critical">Critical</SelectItem>
                      <SelectItem value="high">High</SelectItem>
                      <SelectItem value="medium">Medium</SelectItem>
                      <SelectItem value="low">Low</SelectItem>
                    </SelectContent>
                  </Select>
                  <Select value={mapStatusFilter} onValueChange={setMapStatusFilter}>
                    <SelectTrigger className="w-40">
                      <SelectValue placeholder="Status" />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="all">All Statuses</SelectItem>
                      {Object.entries(STATUS_LABEL).map(([k, label]) => (
                        <SelectItem key={k} value={k}>
                          {label}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                  <Select value={mapCategoryFilter} onValueChange={setMapCategoryFilter}>
                    <SelectTrigger className="w-40">
                      <SelectValue placeholder="Category" />
                    </SelectTrigger>
                    <SelectContent>
                      <SelectItem value="all">All Categories</SelectItem>
                      {Object.entries(CATEGORY_LABEL).map(([k, label]) => (
                        <SelectItem key={k} value={k}>
                          {label}
                        </SelectItem>
                      ))}
                    </SelectContent>
                  </Select>
                  <Badge variant="secondary">
                    {filteredMapReports.length} / {reports.length} pins
                  </Badge>
                </CardContent>
              </Card>

              <div className="grid gap-6 lg:grid-cols-3">
                <Card className="lg:col-span-2">
                  <CardHeader>
                    <CardTitle>Road Defect Map (OpenStreetMap)</CardTitle>
                    <CardDescription>Click any severity pin to inspect defect details</CardDescription>
                  </CardHeader>
                  <CardContent>
                    <MapView
                      reports={filteredMapReports}
                      selectedId={selectedReport?.id ?? null}
                      onSelect={setSelectedReport}
                    />
                  </CardContent>
                </Card>

                <Card>
                  <CardHeader>
                    <CardTitle>Selected Report</CardTitle>
                    <CardDescription>
                      {selectedReport ? selectedReport.id : 'Select a pin on the map'}
                    </CardDescription>
                  </CardHeader>
                  <CardContent className="space-y-4">
                    {selectedReport ? (
                      <>
                        <img
                          src={selectedReport.photo_url}
                          alt={selectedReport.road_name}
                          className="h-40 w-full rounded-lg border object-cover"
                        />
                        <div>
                          <p className="font-semibold">{selectedReport.road_name}</p>
                          <p className="text-sm text-muted-foreground">{selectedReport.area_name}</p>
                        </div>
                        <div className="flex flex-wrap gap-2">
                          <Badge variant={priorityVariant(selectedReport.priority_level)}>
                            Score {selectedReport.priority_score} ({selectedReport.priority_level})
                          </Badge>
                          <Badge variant={statusVariant(selectedReport.status)}>
                            {STATUS_LABEL[selectedReport.status]}
                          </Badge>
                          <Badge variant="outline">{CATEGORY_LABEL[selectedReport.category]}</Badge>
                        </div>
                        <Separator />
                        <p className="text-sm leading-relaxed text-muted-foreground">
                          {selectedReport.description}
                        </p>
                        <div className="grid grid-cols-2 gap-2 rounded-lg bg-muted/50 p-3 text-xs">
                          <div>
                            <span className="text-muted-foreground">Latitude</span>
                            <p className="font-mono">{selectedReport.latitude.toFixed(4)}</p>
                          </div>
                          <div>
                            <span className="text-muted-foreground">Longitude</span>
                            <p className="font-mono">{selectedReport.longitude.toFixed(4)}</p>
                          </div>
                        </div>
                        {canVerify && selectedReport.status === 'pending_review' && (
                          <Button
                            className="w-full"
                            onClick={() => openVerifyDialog(selectedReport)}
                          >
                            Verify Report
                          </Button>
                        )}
                        {canAssign && selectedReport.status === 'verified' && (
                          <Button className="w-full" onClick={() => setAssignTarget(selectedReport)}>
                            Assign Repair Team
                          </Button>
                        )}
                      </>
                    ) : (
                      <p className="text-sm text-muted-foreground">No report selected.</p>
                    )}
                  </CardContent>
                </Card>
              </div>
            </div>
          )}

          {/* ASSIGNMENTS */}
          {activeNav === 'assignments' && (
            <Tabs defaultValue="active">
              <TabsList>
                <TabsTrigger value="active">Active Work Orders</TabsTrigger>
                <TabsTrigger value="completed">Completed</TabsTrigger>
              </TabsList>
              <TabsContent value="active">
                <Card>
                  <CardHeader>
                    <CardTitle>Dispatched Repair Assignments</CardTitle>
                    <CardDescription>Track crew progress and SLA target dates</CardDescription>
                  </CardHeader>
                  <CardContent>
                    <Table>
                      <TableHeader>
                        <TableRow>
                          <TableHead>Order</TableHead>
                          <TableHead>Road</TableHead>
                          <TableHead>Team</TableHead>
                          <TableHead>Target Date</TableHead>
                          <TableHead>Status</TableHead>
                          <TableHead className="text-right">Action</TableHead>
                        </TableRow>
                      </TableHeader>
                      <TableBody>
                        {visibleAssignments
                          .filter((a) => a.status !== 'completed')
                          .map((a) => (
                            <TableRow
                              key={a.id}
                              className="cursor-pointer"
                              onClick={() => setDetailAssignment(a)}
                            >
                              <TableCell className="font-mono text-xs">{a.id}</TableCell>
                              <TableCell>
                                <div className="font-medium">{a.road_name}</div>
                                <div className="text-xs text-muted-foreground">{a.area_name}</div>
                              </TableCell>
                              <TableCell>{a.team_name}</TableCell>
                              <TableCell>
                                <div className="flex items-center gap-2">
                                  <span>{a.target_date}</span>
                                  {a.is_delayed && <Badge variant="critical">Delayed</Badge>}
                                </div>
                              </TableCell>
                              <TableCell>
                                <Badge variant={statusVariant(a.status)}>
                                  {STATUS_LABEL[a.status]}
                                </Badge>
                              </TableCell>
                              <TableCell className="text-right" onClick={(e) => e.stopPropagation()}>
                                {canAdvanceWork && (
                                  <Button
                                    size="sm"
                                    variant="outline"
                                    onClick={() => handleAdvanceAssignment(a)}
                                  >
                                    {a.status === 'assigned' ? 'Start Work' : 'Mark Completed'}
                                  </Button>
                                )}
                              </TableCell>
                            </TableRow>
                          ))}
                      </TableBody>
                    </Table>
                  </CardContent>
                </Card>
              </TabsContent>
              <TabsContent value="completed">
                <Card>
                  <CardHeader>
                    <CardTitle>Completed Repairs</CardTitle>
                  </CardHeader>
                  <CardContent>
                    <Table>
                      <TableHeader>
                        <TableRow>
                          <TableHead>Order</TableHead>
                          <TableHead>Road</TableHead>
                          <TableHead>Team</TableHead>
                          <TableHead>Notes</TableHead>
                        </TableRow>
                      </TableHeader>
                      <TableBody>
                        {visibleAssignments
                          .filter((a) => a.status === 'completed')
                          .map((a) => (
                            <TableRow
                              key={a.id}
                              className="cursor-pointer"
                              onClick={() => setDetailAssignment(a)}
                            >
                              <TableCell className="font-mono text-xs">{a.id}</TableCell>
                              <TableCell>{a.road_name}</TableCell>
                              <TableCell>{a.team_name}</TableCell>
                              <TableCell className="text-muted-foreground">{a.notes}</TableCell>
                            </TableRow>
                          ))}
                      </TableBody>
                    </Table>
                  </CardContent>
                </Card>
              </TabsContent>
            </Tabs>
          )}

          {/* AREAS */}
          {activeNav === 'areas' && (
            <Card>
              <CardHeader>
                <CardTitle>Zones & Traffic Importance Weights</CardTitle>
                <CardDescription>
                  Higher traffic importance increases priority scores for open defects in that zone
                </CardDescription>
              </CardHeader>
              <CardContent>
                <Table>
                  <TableHeader>
                    <TableRow>
                      <TableHead>Zone Code</TableHead>
                      <TableHead>Area Name</TableHead>
                      <TableHead>Traffic Weight (1–5)</TableHead>
                      <TableHead>Open Reports</TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {areas.map((area) => {
                      const openCount = reports.filter(
                        (r) => r.area_id === area.id && r.status !== 'completed'
                      ).length;
                      return (
                        <TableRow
                          key={area.id}
                          className="cursor-pointer"
                          onClick={() => setDetailArea(area)}
                        >
                          <TableCell className="font-mono text-xs">{area.zone_code}</TableCell>
                          <TableCell className="font-medium">{area.name}</TableCell>
                          <TableCell>
                            <Badge variant={area.traffic_importance >= 5 ? 'high' : 'secondary'}>
                              Level {area.traffic_importance} / 5
                            </Badge>
                          </TableCell>
                          <TableCell>{openCount}</TableCell>
                        </TableRow>
                      );
                    })}
                  </TableBody>
                </Table>
              </CardContent>
            </Card>
          )}

          {/* USER ACCOUNTS (ADMIN ONLY) */}
          {activeNav === 'users' && role === 'admin' && (
            <Card>
              <CardHeader>
                <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
                  <div>
                    <CardTitle>User Account Management</CardTitle>
                    <CardDescription>
                      Edit user roles, profile names, and active/suspended access across RaastaCare
                    </CardDescription>
                  </div>
                  <div className="flex flex-wrap items-center gap-2">
                    <div className="relative w-56">
                      <Search className="absolute left-2.5 top-2.5 h-4 w-4 text-muted-foreground" />
                      <Input
                        placeholder="Search name or email..."
                        className="pl-8"
                        value={userSearch}
                        onChange={(e) => setUserSearch(e.target.value)}
                      />
                    </div>
                    <Select value={userRoleFilter} onValueChange={setUserRoleFilter}>
                      <SelectTrigger className="w-36">
                        <SelectValue placeholder="Role" />
                      </SelectTrigger>
                      <SelectContent>
                        <SelectItem value="all">All Roles</SelectItem>
                        <SelectItem value="admin">Admin</SelectItem>
                        <SelectItem value="supervisor">Supervisor</SelectItem>
                        <SelectItem value="crew">Repair Team</SelectItem>
                        <SelectItem value="planner">Planner</SelectItem>
                        <SelectItem value="citizen">Citizen</SelectItem>
                      </SelectContent>
                    </Select>
                  </div>
                </div>
              </CardHeader>
              <CardContent>
                <Table>
                  <TableHeader>
                    <TableRow>
                      <TableHead>Name</TableHead>
                      <TableHead>Email</TableHead>
                      <TableHead>Role</TableHead>
                      <TableHead>Status</TableHead>
                      <TableHead className="text-right">Action</TableHead>
                    </TableRow>
                  </TableHeader>
                  <TableBody>
                    {users
                      .filter((u) => {
                        if (userRoleFilter !== 'all' && u.role !== userRoleFilter) return false;
                        if (userSearch.trim()) {
                          const q = userSearch.toLowerCase();
                          return (
                            u.full_name.toLowerCase().includes(q) ||
                            u.email.toLowerCase().includes(q)
                          );
                        }
                        return true;
                      })
                      .map((u) => (
                        <TableRow
                          key={u.id}
                          className="cursor-pointer"
                          onClick={() => {
                            setEditingUser(u);
                            setEditUserName(u.full_name);
                            setEditUserRole(u.role);
                            setEditUserTeamId(u.team_id ?? teams[0]?.id ?? 't1');
                            setEditUserActive(u.is_active);
                          }}
                        >
                          <TableCell className="font-medium">{u.full_name}</TableCell>
                          <TableCell className="font-mono text-xs text-muted-foreground">
                            {u.email}
                          </TableCell>
                          <TableCell>
                            <Badge variant="outline" className="capitalize">
                              {u.role}
                            </Badge>
                          </TableCell>
                          <TableCell>
                            <Badge variant={u.is_active ? 'low' : 'critical'}>
                              {u.is_active ? 'Active' : 'Suspended'}
                            </Badge>
                          </TableCell>
                          <TableCell className="text-right">
                            <Button size="sm" variant="outline">
                              <UserCog className="h-3.5 w-3.5" />
                              Edit
                            </Button>
                          </TableCell>
                        </TableRow>
                      ))}
                  </TableBody>
                </Table>
              </CardContent>
            </Card>
          )}
        </main>
      </div>

      {/* Edit User Account Dialog (Admin) */}
      <Dialog open={!!editingUser} onOpenChange={(open) => !open && setEditingUser(null)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Edit User Account</DialogTitle>
            <DialogDescription>{editingUser?.email}</DialogDescription>
          </DialogHeader>
          <div className="grid gap-3 py-2">
            <div className="grid gap-1.5">
              <Label htmlFor="edit-user-name">Full Name</Label>
              <Input
                id="edit-user-name"
                value={editUserName}
                onChange={(e) => setEditUserName(e.target.value)}
              />
            </div>
            <div className="grid gap-1.5">
              <Label>Role</Label>
              {editingUser?.role === 'admin' ? (
                <Input value="Admin (protected — cannot be reassigned)" disabled />
              ) : (
                <Select value={editUserRole} onValueChange={(v) => setEditUserRole(v as UserRole)}>
                  <SelectTrigger>
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="citizen">Citizen</SelectItem>
                    <SelectItem value="supervisor">Supervisor</SelectItem>
                    <SelectItem value="crew">Repair Team (Crew)</SelectItem>
                    <SelectItem value="planner">Planner</SelectItem>
                  </SelectContent>
                </Select>
              )}
              <p className="text-[11px] text-muted-foreground">
                Admin privileges cannot be granted to other accounts from this panel.
              </p>
            </div>
            {editUserRole === 'crew' && (
              <div className="grid gap-1.5">
                <Label>Linked Repair Team</Label>
                <Select value={editUserTeamId} onValueChange={setEditUserTeamId}>
                  <SelectTrigger>
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    {teams.map((t) => (
                      <SelectItem key={t.id} value={t.id}>
                        {t.team_name}
                      </SelectItem>
                    ))}
                  </SelectContent>
                </Select>
              </div>
            )}
            <div className="grid gap-1.5">
              <Label>Account Status</Label>
              <Select
                value={editUserActive ? 'active' : 'suspended'}
                onValueChange={(v) => setEditUserActive(v === 'active')}
              >
                <SelectTrigger>
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  <SelectItem value="active">Active</SelectItem>
                  <SelectItem value="suspended">Suspended</SelectItem>
                </SelectContent>
              </Select>
            </div>
          </div>
          <DialogFooter>
            <Button variant="outline" onClick={() => setEditingUser(null)}>
              Cancel
            </Button>
            <Button
              onClick={() => {
                if (!editingUser) return;
                setUsers((prev) =>
                  prev.map((u) =>
                    u.id === editingUser.id
                      ? {
                          ...u,
                          full_name: editUserName.trim() || u.full_name,
                          role: editUserRole,
                          team_id: editUserRole === 'crew' ? editUserTeamId : null,
                          is_active: editUserActive,
                        }
                      : u
                  )
                );
                setEditingUser(null);
              }}
            >
              Save Changes
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Report Detail Dialog */}
      <Dialog open={!!detailReport} onOpenChange={(open) => !open && setDetailReport(null)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>{detailReport?.road_name}</DialogTitle>
            <DialogDescription>
              {detailReport?.id} · {detailReport?.area_name}
            </DialogDescription>
          </DialogHeader>
          {detailReport && (
            <div className="space-y-4 py-1">
              <img
                src={detailReport.photo_url}
                alt={detailReport.road_name}
                className="h-44 w-full rounded-lg border object-cover"
              />
              <div className="flex flex-wrap gap-2">
                <Badge variant={priorityVariant(detailReport.priority_level)}>
                  Score {detailReport.priority_score} ({detailReport.priority_level})
                </Badge>
                <Badge variant={statusVariant(detailReport.status)}>
                  {STATUS_LABEL[detailReport.status]}
                </Badge>
                <Badge variant="outline">{CATEGORY_LABEL[detailReport.category]}</Badge>
              </div>
              <p className="text-sm leading-relaxed text-muted-foreground">
                {detailReport.description}
              </p>
              {detailReport.completion_photo_url && (
                <div className="space-y-1.5">
                  <p className="text-xs font-semibold uppercase tracking-wider text-muted-foreground">
                    After-Repair Proof
                  </p>
                  <img
                    src={detailReport.completion_photo_url}
                    alt="Completion proof"
                    className="h-36 w-full rounded-lg border object-cover"
                  />
                  {detailReport.completion_notes && (
                    <p className="text-xs text-muted-foreground">{detailReport.completion_notes}</p>
                  )}
                </div>
              )}
              <div className="grid grid-cols-2 gap-3 rounded-lg bg-muted/50 p-3 text-xs">
                <div>
                  <span className="text-muted-foreground">Reporter</span>
                  <p className="font-semibold">{detailReport.reporter_name}</p>
                </div>
                <div>
                  <span className="text-muted-foreground">Safety Risk</span>
                  <p className="font-semibold">Level {detailReport.safety_risk_level} / 5</p>
                </div>
                <div>
                  <span className="text-muted-foreground">Assigned Team</span>
                  <p className="font-semibold">{detailReport.assigned_team ?? 'Unassigned'}</p>
                </div>
                <div>
                  <span className="text-muted-foreground">Coordinates</span>
                  <p className="font-mono">
                    {detailReport.latitude.toFixed(4)}, {detailReport.longitude.toFixed(4)}
                  </p>
                </div>
              </div>
            </div>
          )}
          <DialogFooter>
            {canVerify && detailReport?.status === 'pending_review' && (
              <Button
                variant="outline"
                onClick={() => {
                  openVerifyDialog(detailReport);
                  setDetailReport(null);
                }}
              >
                Verify Report
              </Button>
            )}
            {canAssign && detailReport?.status === 'verified' && (
              <Button
                onClick={() => {
                  setAssignTarget(detailReport);
                  setDetailReport(null);
                }}
              >
                Assign Team
              </Button>
            )}
            <Button
              variant="secondary"
              onClick={() => {
                if (detailReport) {
                  setSelectedReport(detailReport);
                  setActiveNav('map');
                }
                setDetailReport(null);
              }}
            >
              View on Map
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Assignment Detail Dialog */}
      <Dialog open={!!detailAssignment} onOpenChange={(open) => !open && setDetailAssignment(null)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Work Order {detailAssignment?.id}</DialogTitle>
            <DialogDescription>
              {detailAssignment?.road_name} · {detailAssignment?.area_name}
            </DialogDescription>
          </DialogHeader>
          {detailAssignment && (
            <div className="space-y-3 py-1 text-sm">
              <img
                src={detailAssignment.report_photo_url}
                alt={detailAssignment.road_name}
                className="h-36 w-full rounded-lg border object-cover"
              />
              <div className="flex flex-wrap gap-2">
                <Badge variant={priorityVariant(detailAssignment.priority_level)}>
                  {detailAssignment.priority_level} priority
                </Badge>
                <Badge variant={statusVariant(detailAssignment.status)}>
                  {STATUS_LABEL[detailAssignment.status]}
                </Badge>
                {detailAssignment.is_delayed && <Badge variant="critical">Delayed</Badge>}
              </div>
              <div className="grid grid-cols-2 gap-3 rounded-lg bg-muted/50 p-3 text-xs">
                <div>
                  <span className="text-muted-foreground">Assigned Team</span>
                  <p className="font-semibold">{detailAssignment.team_name}</p>
                </div>
                <div>
                  <span className="text-muted-foreground">Target Date</span>
                  <p className="font-semibold">{detailAssignment.target_date}</p>
                </div>
                <div>
                  <span className="text-muted-foreground">Linked Report</span>
                  <p className="font-mono">{detailAssignment.report_id}</p>
                </div>
              </div>
              {detailAssignment.notes && (
                <p className="text-muted-foreground">{detailAssignment.notes}</p>
              )}
              {detailAssignment.completion_photo_url && (
                <div className="space-y-1.5">
                  <p className="text-xs font-semibold uppercase tracking-wider text-muted-foreground">
                    Completion Proof Photo
                  </p>
                  <img
                    src={detailAssignment.completion_photo_url}
                    alt="Completion proof"
                    className="h-36 w-full rounded-lg border object-cover"
                  />
                  {detailAssignment.completion_notes && (
                    <p className="text-xs text-muted-foreground">
                      {detailAssignment.completion_notes}
                    </p>
                  )}
                </div>
              )}
            </div>
          )}
          <DialogFooter>
            <Button variant="outline" onClick={() => setDetailAssignment(null)}>
              Close
            </Button>
            {canAdvanceWork && detailAssignment && detailAssignment.status !== 'completed' && (
              <Button
                onClick={() => {
                  handleAdvanceAssignment(detailAssignment);
                  setDetailAssignment(null);
                }}
              >
                {detailAssignment.status === 'assigned' ? 'Start Work' : 'Mark Completed'}
              </Button>
            )}
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Team Detail Dialog */}
      <Dialog open={!!detailTeam} onOpenChange={(open) => !open && setDetailTeam(null)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>{detailTeam?.team_name}</DialogTitle>
            <DialogDescription>{detailTeam?.specialization}</DialogDescription>
          </DialogHeader>
          {detailTeam && (
            <div className="space-y-3 py-1 text-sm">
              <Badge variant={detailTeam.is_active ? 'low' : 'secondary'}>
                {detailTeam.is_active ? 'Active Crew' : 'Offline'}
              </Badge>
              <div className="space-y-2">
                <p className="text-xs font-semibold uppercase tracking-wider text-muted-foreground">
                  Assigned Work Orders
                </p>
                {assignments.filter((a) => a.team_id === detailTeam.id).length === 0 ? (
                  <p className="text-xs text-muted-foreground">No work orders currently assigned.</p>
                ) : (
                  assignments
                    .filter((a) => a.team_id === detailTeam.id)
                    .map((a) => (
                      <div key={a.id} className="flex items-center justify-between rounded-lg border p-2.5 text-xs">
                        <div>
                          <p className="font-medium">{a.road_name}</p>
                          <p className="text-muted-foreground">Target: {a.target_date}</p>
                        </div>
                        <Badge variant={statusVariant(a.status)}>{STATUS_LABEL[a.status]}</Badge>
                      </div>
                    ))
                )}
              </div>
            </div>
          )}
          <DialogFooter>
            <Button variant="outline" onClick={() => setDetailTeam(null)}>
              Close
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Area Detail Dialog */}
      <Dialog open={!!detailArea} onOpenChange={(open) => !open && setDetailArea(null)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>{detailArea?.name}</DialogTitle>
            <DialogDescription>
              Zone {detailArea?.zone_code} · Traffic Weight Level {detailArea?.traffic_importance} / 5
            </DialogDescription>
          </DialogHeader>
          {detailArea && (
            <div className="space-y-2 py-1">
              <p className="text-xs font-semibold uppercase tracking-wider text-muted-foreground">
                Reports in this Zone
              </p>
              {reports.filter((r) => r.area_id === detailArea.id).length === 0 ? (
                <p className="text-xs text-muted-foreground">No reports logged in this zone.</p>
              ) : (
                reports
                  .filter((r) => r.area_id === detailArea.id)
                  .map((r) => (
                    <div
                      key={r.id}
                      className="flex cursor-pointer items-center justify-between rounded-lg border p-2.5 text-xs hover:bg-muted/40"
                      onClick={() => {
                        setDetailArea(null);
                        setDetailReport(r);
                      }}
                    >
                      <div>
                        <p className="font-medium">{r.road_name}</p>
                        <p className="text-muted-foreground">{CATEGORY_LABEL[r.category]}</p>
                      </div>
                      <Badge variant={priorityVariant(r.priority_level)}>
                        {r.priority_score} · {r.priority_level}
                      </Badge>
                    </div>
                  ))
              )}
            </div>
          )}
          <DialogFooter>
            <Button variant="outline" onClick={() => setDetailArea(null)}>
              Close
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Verify Report Dialog (Shows Defect Photo) */}
      <Dialog open={!!verifyTarget} onOpenChange={(open) => !open && setVerifyTarget(null)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Verify Road Defect Report</DialogTitle>
            <DialogDescription>
              Inspect submitted photo evidence before approving {verifyTarget?.id}.
            </DialogDescription>
          </DialogHeader>
          {verifyTarget && (
            <div className="grid gap-3 py-1">
              <img
                src={verifyTarget.photo_url}
                alt={verifyTarget.road_name}
                className="h-44 w-full rounded-lg border object-cover"
              />
              <div>
                <p className="text-sm font-semibold">{verifyTarget.road_name}</p>
                <p className="text-xs text-muted-foreground">{verifyTarget.description}</p>
              </div>
              <div className="grid gap-1.5">
                <Label>Verified Severity</Label>
                <Select
                  value={verifySeverity}
                  onValueChange={(v) => setVerifySeverity(v as Severity)}
                >
                  <SelectTrigger>
                    <SelectValue />
                  </SelectTrigger>
                  <SelectContent>
                    <SelectItem value="low">Low</SelectItem>
                    <SelectItem value="medium">Medium</SelectItem>
                    <SelectItem value="high">High</SelectItem>
                    <SelectItem value="critical">Critical</SelectItem>
                  </SelectContent>
                </Select>
              </div>
              <div className="grid gap-1.5">
                <Label htmlFor="verify-remarks">Verification Remarks (Optional)</Label>
                <Textarea
                  id="verify-remarks"
                  placeholder="Inspection notes for dispatch team..."
                  value={verifyRemarks}
                  onChange={(e) => setVerifyRemarks(e.target.value)}
                />
              </div>
            </div>
          )}
          <DialogFooter>
            <Button variant="outline" onClick={() => setVerifyTarget(null)}>
              Cancel
            </Button>
            <Button onClick={handleConfirmVerify}>Approve & Verify</Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Complete Repair Dialog (Crew — Requires Notes + Proof Photo) */}
      <Dialog open={!!completeTarget} onOpenChange={(open) => !open && setCompleteTarget(null)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Mark Repair Completed</DialogTitle>
            <DialogDescription>
              {completeTarget?.id} · {completeTarget?.road_name} — completion details and after-repair photo are required.
            </DialogDescription>
          </DialogHeader>
          <div className="grid gap-3 py-1">
            <div className="grid gap-1.5">
              <Label htmlFor="completion-notes">Repair Work Summary (Required)</Label>
              <Textarea
                id="completion-notes"
                placeholder="Describe materials used, patch dimensions, curing/compaction status..."
                value={completionNotes}
                onChange={(e) => {
                  setCompletionNotes(e.target.value);
                  setCompletionError(null);
                }}
              />
            </div>
            <div className="grid gap-1.5">
              <Label htmlFor="completion-photo">After-Repair Proof Photo (Required)</Label>
              <label
                htmlFor="completion-photo"
                className="flex cursor-pointer items-center justify-between rounded-md border border-dashed border-input bg-muted/40 px-3 py-2 text-xs text-muted-foreground hover:bg-muted/70"
              >
                <span className="flex items-center gap-2">
                  <Camera className="h-4 w-4" />
                  {completionPhotoName ?? 'Attach after-repair photo (.jpg, .png) — required'}
                </span>
                <span className="font-medium text-foreground">Browse</span>
              </label>
              <input
                id="completion-photo"
                type="file"
                accept="image/*"
                className="hidden"
                onChange={(e) => {
                  const file = e.target.files?.[0];
                  if (file) {
                    setCompletionPhotoName(file.name);
                    setCompletionPhotoUrl(URL.createObjectURL(file));
                    setCompletionError(null);
                  }
                }}
              />
              {completionPhotoUrl && (
                <img
                  src={completionPhotoUrl}
                  alt="Completion proof preview"
                  className="h-36 w-full rounded-lg border object-cover"
                />
              )}
            </div>
            {completionError && (
              <p className="rounded-md border border-destructive/30 bg-destructive/10 px-3 py-2 text-xs text-destructive">
                {completionError}
              </p>
            )}
          </div>
          <DialogFooter>
            <Button variant="outline" onClick={() => setCompleteTarget(null)}>
              Cancel
            </Button>
            <Button onClick={handleConfirmCompletion}>Submit & Mark Completed</Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Assign Team Dialog (Shows Defect Photo) */}
      <Dialog open={!!assignTarget} onOpenChange={(open) => !open && setAssignTarget(null)}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Dispatch Repair Team</DialogTitle>
            <DialogDescription>
              Assign a crew to {assignTarget?.road_name} ({assignTarget?.id}).
            </DialogDescription>
          </DialogHeader>
          <div className="grid gap-3 py-2">
            {assignTarget && (
              <img
                src={assignTarget.photo_url}
                alt={assignTarget.road_name}
                className="h-36 w-full rounded-lg border object-cover"
              />
            )}
            <div className="grid gap-1.5">
              <Label>Repair Team</Label>
              <Select value={selectedTeamId} onValueChange={setSelectedTeamId}>
                <SelectTrigger>
                  <SelectValue />
                </SelectTrigger>
                <SelectContent>
                  {teams
                    .filter((t) => t.is_active)
                    .map((t) => (
                      <SelectItem key={t.id} value={t.id}>
                        {t.team_name} — {t.specialization}
                      </SelectItem>
                    ))}
                </SelectContent>
              </Select>
            </div>
            <div className="grid gap-1.5">
              <Label htmlFor="target-date">Target Completion Date</Label>
              <Input
                id="target-date"
                type="date"
                value={targetDate}
                onChange={(e) => setTargetDate(e.target.value)}
              />
            </div>
          </div>
          <DialogFooter>
            <Button variant="outline" onClick={() => setAssignTarget(null)}>
              Cancel
            </Button>
            <Button onClick={handleAssignTeam}>Confirm Dispatch</Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* API Connection Dialog */}
      <Dialog open={apiDialogOpen} onOpenChange={setApiDialogOpen}>
        <DialogContent>
          <DialogHeader>
            <DialogTitle>Backend API Connection</DialogTitle>
            <DialogDescription>
              Connect to your Fastify + Supabase backend on Vercel or localhost.
            </DialogDescription>
          </DialogHeader>
          <div className="grid gap-3 py-2">
            <div className="grid gap-1.5">
              <Label htmlFor="api-url">API Base URL</Label>
              <Input
                id="api-url"
                value={apiConfig.baseUrl}
                onChange={(e) => setApiConfig((c) => ({ ...c, baseUrl: e.target.value }))}
                placeholder="https://your-backend.vercel.app/api/v1"
              />
            </div>
            <div className="grid gap-1.5">
              <Label htmlFor="api-token">Supabase JWT Bearer Token</Label>
              <Input
                id="api-token"
                type="password"
                value={apiConfig.token}
                onChange={(e) => setApiConfig((c) => ({ ...c, token: e.target.value }))}
                placeholder="eyJhbGciOi..."
              />
            </div>
            {syncMessage && <p className="text-xs text-muted-foreground">{syncMessage}</p>}
          </div>
          <DialogFooter>
            <Button
              variant="outline"
              onClick={() => {
                setConnectionMode('demo');
                setSyncMessage(null);
                setApiDialogOpen(false);
              }}
            >
              Use Demo Mode
            </Button>
            <Button onClick={handleConnectLive}>Connect Live</Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}
