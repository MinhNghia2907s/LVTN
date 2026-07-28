export const TOUR_REGIONS = [
  { label: 'Miền Bắc', value: 'Miền Bắc' },
  { label: 'Miền Trung', value: 'Miền Trung' },
  { label: 'Miền Nam', value: 'Miền Nam' },
];

export const TOUR_REGION_FILTER_OPTIONS = [
  { label: 'Tất cả điểm đến', value: 'all' },
  ...TOUR_REGIONS,
];

const regionFallbackLabels = new Map(TOUR_REGIONS.map((region) => [region.value, region.label]));

const regionAliasLabels = new Map([
  ['Tây Nguyên', 'Miền Trung'],
  ['Miền Tây', 'Miền Nam'],
]);

export function getTourRegionLabel(region) {
  return regionFallbackLabels.get(region) || regionAliasLabels.get(region) || region || 'Chưa phân vùng';
}
