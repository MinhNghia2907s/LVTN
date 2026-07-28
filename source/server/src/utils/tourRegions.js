export const TOUR_REGIONS = ['Miền Bắc', 'Miền Trung', 'Miền Nam'];

const TOUR_REGION_ALIAS_MAP = new Map([
  ['bac', 'Miền Bắc'],
  ['mienbac', 'Miền Bắc'],
  ['north', 'Miền Bắc'],
  ['northern', 'Miền Bắc'],
  ['trung', 'Miền Trung'],
  ['mientrung', 'Miền Trung'],
  ['central', 'Miền Trung'],
  ['centralvietnam', 'Miền Trung'],
  ['taynguyen', 'Miền Trung'],
  ['caonguyen', 'Miền Trung'],
  ['nam', 'Miền Nam'],
  ['miennam', 'Miền Nam'],
  ['south', 'Miền Nam'],
  ['southern', 'Miền Nam'],
  ['mientay', 'Miền Nam'],
]);

const TOUR_REGION_SEARCH_VALUES = {
  'Miền Bắc': ['Miền Bắc', 'Bắc', 'north', 'northern'],
  'Miền Trung': ['Miền Trung', 'Trung', 'Tây Nguyên', 'central', 'central vietnam'],
  'Miền Nam': ['Miền Nam', 'Nam', 'Miền Tây', 'south', 'southern'],
};

export const TOUR_REGION_LABELS = TOUR_REGIONS.reduce(
  (labels, region) => ({
    ...labels,
    [region]: region,
  }),
  {},
);

function normalizeRegionKey(value) {
  return String(value || '')
    .trim()
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/đ/g, 'd')
    .replace(/[^a-z0-9]/g, '');
}

export function normalizeTourRegion(value) {
  const region = String(value || '').trim();

  if (TOUR_REGIONS.includes(region)) {
    return region;
  }

  return TOUR_REGION_ALIAS_MAP.get(normalizeRegionKey(region)) || '';
}

export function isValidTourRegion(value) {
  return Boolean(normalizeTourRegion(value));
}

export function getTourRegionSearchValues(value) {
  const normalizedRegion = normalizeTourRegion(value);

  return normalizedRegion ? TOUR_REGION_SEARCH_VALUES[normalizedRegion] : [];
}
