import type { Area, RepairAssignment, RepairTeam, RoadReport } from '@/types/domain';

export const DEMO_AREAS: Area[] = [
  { id: 'a1', name: 'Sector F-7 Jinnah Super', zone_code: 'ISB-F7', traffic_importance: 5 },
  { id: 'a2', name: 'Blue Area (Jinnah Ave)', zone_code: 'ISB-BA', traffic_importance: 5 },
  { id: 'a3', name: 'Sector G-10 Markaz', zone_code: 'ISB-G10', traffic_importance: 4 },
  { id: 'a4', name: 'Sector I-8/4 Corridor', zone_code: 'ISB-I8', traffic_importance: 4 },
  { id: 'a5', name: 'Kashmir / Srinagar Hwy', zone_code: 'ISB-SH', traffic_importance: 5 },
  { id: 'a6', name: 'Sector F-11 Service Rd', zone_code: 'ISB-F11', traffic_importance: 3 },
];

export const DEMO_TEAMS: RepairTeam[] = [
  { id: 't1', team_name: 'Alpha Road Crew', specialization: 'Asphalt, Potholes & Surface Repair', is_active: true },
];

export const DEMO_REPORTS: RoadReport[] = [
  {
    id: 'RDR-2026-0201',
    area_id: 'a2',
    area_name: 'Blue Area (Jinnah Ave)',
    road_name: 'Jinnah Avenue Westbound near Stock Exchange',
    category: 'pothole',
    reporter_severity: 'critical',
    verified_severity: 'critical',
    safety_risk_level: 5,
    priority_score: 97,
    priority_level: 'critical',
    status: 'verified',
    description: 'Deep 20cm crater in center lane damaging suspension and forcing abrupt lane changes during peak office hours.',
    latitude: 33.7114,
    longitude: 73.0542,
    created_at: '2026-12-23T07:45:00Z',
    reporter_name: 'Usman Tariq',
    photo_url: 'https://images.unsplash.com/photo-1515162816999-a0c47dc192f7?auto=format&fit=crop&w=900&q=80',
  },
  {
    id: 'RDR-2026-0202',
    area_id: 'a5',
    area_name: 'Kashmir / Srinagar Hwy',
    road_name: 'Srinagar Highway Zero Point Slip Lane',
    category: 'flooding',
    reporter_severity: 'critical',
    verified_severity: 'critical',
    safety_risk_level: 5,
    priority_score: 94,
    priority_level: 'critical',
    status: 'in_progress',
    description: 'Clogged culvert backing up 15cm of standing water across both slip lanes; severe hydroplaning hazard.',
    latitude: 33.6889,
    longitude: 73.0667,
    created_at: '2026-12-22T16:10:00Z',
    reporter_name: 'Sana Mir',
    photo_url: 'https://images.unsplash.com/photo-1547683905-f686c993aae5?auto=format&fit=crop&w=900&q=80',
    assigned_team: 'Alpha Road Crew',
  },
  {
    id: 'RDR-2026-0203',
    area_id: 'a1',
    area_name: 'Sector F-7 Jinnah Super',
    road_name: 'College Road F-7/2 Intersection',
    category: 'crack',
    reporter_severity: 'high',
    verified_severity: null,
    safety_risk_level: 4,
    priority_score: 84,
    priority_level: 'high',
    status: 'pending_review',
    description: 'Severe alligator cracking spreading across 18m stretch with loose aggregate breaking free.',
    latitude: 33.7215,
    longitude: 73.0561,
    created_at: '2026-12-24T04:20:00Z',
    reporter_name: 'Bilal Ahmed',
    photo_url: 'https://images.unsplash.com/photo-1590674899484-d5640e854abe?auto=format&fit=crop&w=900&q=80',
  },
  {
    id: 'RDR-2026-0204',
    area_id: 'a3',
    area_name: 'Sector G-10 Markaz',
    road_name: 'Bela Road Service Lane G-10/4',
    category: 'broken_edge',
    reporter_severity: 'high',
    verified_severity: 'high',
    safety_risk_level: 4,
    priority_score: 81,
    priority_level: 'high',
    status: 'assigned',
    description: 'Eroded asphalt shoulder dropping 14cm into open storm channel next to school bus stop.',
    latitude: 33.6798,
    longitude: 73.0168,
    created_at: '2026-12-23T11:30:00Z',
    reporter_name: 'Ayesha Siddiqui',
    photo_url: 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?auto=format&fit=crop&w=900&q=80',
    assigned_team: 'Alpha Road Crew',
  },
  {
    id: 'RDR-2026-0205',
    area_id: 'a4',
    area_name: 'Sector I-8/4 Corridor',
    road_name: 'Faizabad Link Double Road',
    category: 'uneven_surface',
    reporter_severity: 'medium',
    verified_severity: 'medium',
    safety_risk_level: 3,
    priority_score: 64,
    priority_level: 'medium',
    status: 'completed',
    description: 'Heavy-vehicle asphalt rutting causing unstable steering for motorcycles.',
    latitude: 33.6675,
    longitude: 73.0762,
    created_at: '2026-12-19T09:15:00Z',
    reporter_name: 'Kamran Raza',
    photo_url: 'https://images.unsplash.com/photo-1519003722824-194d4455a60c?auto=format&fit=crop&w=900&q=80',
    completion_photo_url: 'https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?auto=format&fit=crop&w=900&q=80',
    completion_notes: 'Milled 22m rutted lane, applied tack coat, and compacted 50mm hot-mix asphalt.',
    assigned_team: 'Alpha Road Crew',
  },
  {
    id: 'RDR-2026-0206',
    area_id: 'a6',
    area_name: 'Sector F-11 Service Rd',
    road_name: 'Hilal Road F-11/3 Roundabout',
    category: 'signage',
    reporter_severity: 'medium',
    verified_severity: null,
    safety_risk_level: 3,
    priority_score: 52,
    priority_level: 'medium',
    status: 'pending_review',
    description: 'Reflective yield sign bent and unreadable at night approaching roundabout.',
    latitude: 33.6841,
    longitude: 72.9892,
    created_at: '2026-12-24T02:50:00Z',
    reporter_name: 'Zainab Malik',
    photo_url: 'https://images.unsplash.com/photo-1508739773434-c26b3d09e071?auto=format&fit=crop&w=900&q=80',
  },
];

export const DEMO_ASSIGNMENTS: RepairAssignment[] = [
  {
    id: 'WO-301',
    report_id: 'RDR-2026-0202',
    road_name: 'Srinagar Highway Zero Point Slip Lane',
    area_name: 'Kashmir / Srinagar Hwy',
    team_id: 't1',
    team_name: 'Alpha Road Crew',
    status: 'in_progress',
    priority_level: 'critical',
    target_date: '2026-12-24',
    is_delayed: false,
    notes: 'Jetting truck on site clearing storm culvert; asphalt edge patching next.',
    report_photo_url: 'https://images.unsplash.com/photo-1547683905-f686c993aae5?auto=format&fit=crop&w=900&q=80',
  },
  {
    id: 'WO-302',
    report_id: 'RDR-2026-0204',
    road_name: 'Bela Road Service Lane G-10/4',
    area_name: 'Sector G-10 Markaz',
    team_id: 't1',
    team_name: 'Alpha Road Crew',
    status: 'assigned',
    priority_level: 'high',
    target_date: '2026-12-26',
    is_delayed: false,
    notes: 'Scheduled for early morning curb reinforcement and asphalt shoulder fill.',
    report_photo_url: 'https://images.unsplash.com/photo-1621905252507-b35492cc74b4?auto=format&fit=crop&w=900&q=80',
  },
  {
    id: 'WO-303',
    report_id: 'RDR-2026-0205',
    road_name: 'Faizabad Link Double Road',
    area_name: 'Sector I-8/4 Corridor',
    team_id: 't1',
    team_name: 'Alpha Road Crew',
    status: 'completed',
    priority_level: 'medium',
    target_date: '2026-12-21',
    is_delayed: false,
    notes: 'Full lane resurfacing finished ahead of schedule.',
    report_photo_url: 'https://images.unsplash.com/photo-1519003722824-194d4455a60c?auto=format&fit=crop&w=900&q=80',
    completion_notes: 'Milled 22m rutted lane, applied tack coat, and compacted 50mm hot-mix asphalt.',
    completion_photo_url: 'https://images.unsplash.com/photo-1469854523086-cc02fe5d8800?auto=format&fit=crop&w=900&q=80',
  },
];

export interface ApiConfig {
  baseUrl: string;
  token: string;
}

export async function apiFetch<T>(
  path: string,
  config: ApiConfig,
  init?: RequestInit
): Promise<T> {
  const base = config.baseUrl.replace(/\/$/, '');
  const res = await fetch(`${base}${path}`, {
    ...init,
    headers: {
      'Content-Type': 'application/json',
      ...(config.token ? { Authorization: `Bearer ${config.token}` } : {}),
      ...(init?.headers ?? {}),
    },
  });
  if (!res.ok) {
    const text = await res.text();
    throw new Error(`API ${res.status}: ${text || res.statusText}`);
  }
  return (await res.json()) as T;
}
