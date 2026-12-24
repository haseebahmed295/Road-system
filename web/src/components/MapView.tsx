import { useEffect, useRef } from 'react';
import maplibregl from 'maplibre-gl';
import type { RoadReport } from '@/types/domain';

interface MapViewProps {
  reports: RoadReport[];
  selectedId: string | null;
  onSelect: (report: RoadReport) => void;
}

const PRIORITY_COLOR: Record<string, string> = {
  critical: '#dc2626',
  high: '#ea580c',
  medium: '#d97706',
  low: '#059669',
};

export function MapView({ reports, selectedId, onSelect }: MapViewProps) {
  const containerRef = useRef<HTMLDivElement | null>(null);
  const mapRef = useRef<maplibregl.Map | null>(null);
  const markersRef = useRef<maplibregl.Marker[]>([]);

  useEffect(() => {
    if (!containerRef.current || mapRef.current) return;

    const map = new maplibregl.Map({
      container: containerRef.current,
      style: {
        version: 8,
        sources: {
          osm: {
            type: 'raster',
            tiles: ['https://tile.openstreetmap.org/{z}/{x}/{y}.png'],
            tileSize: 256,
            attribution: '&copy; OpenStreetMap contributors',
          },
        },
        layers: [{ id: 'osm', type: 'raster', source: 'osm' }],
      },
      center: [73.0479, 33.6844], // Islamabad
      zoom: 12,
    });

    map.addControl(new maplibregl.NavigationControl(), 'top-right');
    mapRef.current = map;

    return () => {
      map.remove();
      mapRef.current = null;
    };
  }, []);

  useEffect(() => {
    const map = mapRef.current;
    if (!map) return;

    markersRef.current.forEach((m) => m.remove());
    markersRef.current = [];

    reports.forEach((report) => {
      const el = document.createElement('button');
      el.type = 'button';
      const color = PRIORITY_COLOR[report.priority_level] ?? '#2563eb';
      const isSelected = report.id === selectedId;
      el.style.width = isSelected ? '22px' : '16px';
      el.style.height = isSelected ? '22px' : '16px';
      el.style.borderRadius = '9999px';
      el.style.backgroundColor = color;
      el.style.border = isSelected ? '3px solid #0f172a' : '2px solid #ffffff';
      el.style.boxShadow = '0 2px 6px rgba(0,0,0,0.35)';
      el.style.cursor = 'pointer';
      el.title = `${report.road_name} (${report.priority_level})`;

      el.addEventListener('click', () => onSelect(report));

      const marker = new maplibregl.Marker({ element: el })
        .setLngLat([report.longitude, report.latitude])
        .addTo(map);

      markersRef.current.push(marker);
    });
  }, [reports, selectedId, onSelect]);

  return <div ref={containerRef} className="h-[520px] w-full rounded-lg border overflow-hidden" />;
}
