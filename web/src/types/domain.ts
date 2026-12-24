export type UserRole = 'citizen' | 'admin' | 'supervisor' | 'crew' | 'planner';
export type Severity = 'low' | 'medium' | 'high' | 'critical';
export type PriorityLevel = 'low' | 'medium' | 'high' | 'critical';
export type ReportCategory =
  | 'pothole'
  | 'crack'
  | 'broken_edge'
  | 'uneven_surface'
  | 'flooding'
  | 'signage'
  | 'other';

export type ReportStatus =
  | 'pending_review'
  | 'verified'
  | 'assigned'
  | 'in_progress'
  | 'completed'
  | 'rejected_duplicate';

export interface Area {
  id: string;
  name: string;
  zone_code: string;
  traffic_importance: number;
  created_at?: string;
}

export interface RepairTeam {
  id: string;
  team_name: string;
  specialization: string;
  is_active: boolean;
}

export interface RoadReport {
  id: string;
  area_id: string;
  area_name: string;
  road_name: string;
  category: ReportCategory;
  reporter_severity: Severity;
  verified_severity?: Severity | null;
  safety_risk_level: number;
  priority_score: number;
  priority_level: PriorityLevel;
  status: ReportStatus;
  description: string;
  latitude: number;
  longitude: number;
  created_at: string;
  reporter_name: string;
  photo_url: string;
  completion_photo_url?: string | null;
  completion_notes?: string | null;
  assigned_team?: string | null;
}

export interface RepairAssignment {
  id: string;
  report_id: string;
  road_name: string;
  area_name: string;
  team_id: string;
  team_name: string;
  status: ReportStatus;
  priority_level: PriorityLevel;
  target_date: string;
  is_delayed: boolean;
  notes?: string | null;
  report_photo_url: string;
  completion_notes?: string | null;
  completion_photo_url?: string | null;
}
