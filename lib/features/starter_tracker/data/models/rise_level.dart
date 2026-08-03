enum RiseLevel { rendah, sedang, tinggi }

const double kRiseLowThreshold = 1.5;

const double kRiseHighThreshold = 2.0;

RiseLevel classifyRiseLevel(double multiplier) {
  if (multiplier < kRiseLowThreshold) return RiseLevel.rendah;
  if (multiplier <= kRiseHighThreshold) return RiseLevel.sedang;
  return RiseLevel.tinggi;
}
