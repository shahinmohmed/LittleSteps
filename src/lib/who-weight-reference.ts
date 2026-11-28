/** WHO Child Growth Standards, weight-for-age simplified field tables (kg).
 * Monthly median series: birth to 60 completed months. Weekly series: birth to 13 weeks.
 * Source: WHO, https://www.who.int/tools/child-growth-standards/standards/weight-for-age
 */
export type ReferenceSex = "female" | "male";

const monthlyMedianKg: Record<ReferenceSex, number[]> = {
  female: [3.2,4.2,5.1,5.8,6.4,6.9,7.3,7.6,7.9,8.2,8.5,8.7,8.9,9.2,9.4,9.6,9.8,10.0,10.2,10.4,10.6,10.9,11.1,11.3,11.5,11.7,11.9,12.1,12.3,12.5,12.7,12.9,13.1,13.3,13.5,13.7,13.9,14.0,14.2,14.4,14.6,14.8,15.0,15.2,15.3,15.5,15.7,15.9,16.1,16.3,16.4,16.6,16.8,17.0,17.2,17.3,17.5,17.7,17.9,18.0,18.2],
  male: [3.3,4.5,5.6,6.4,7.0,7.5,7.9,8.3,8.6,8.9,9.2,9.4,9.6,9.9,10.1,10.3,10.5,10.7,10.9,11.1,11.3,11.5,11.8,12.0,12.2,12.4,12.5,12.7,12.9,13.1,13.3,13.5,13.7,13.8,14.0,14.2,14.3,14.5,14.7,14.8,15.0,15.2,15.3,15.5,15.7,15.8,16.0,16.2,16.3,16.5,16.7,16.8,17.0,17.2,17.3,17.5,17.7,17.8,18.0,18.2,18.3],
};

const weeklyMedianKg: Record<ReferenceSex, number[]> = {
  female: [3.2,3.3,3.6,3.8,4.1,4.3,4.6,4.8,5.0,5.2,5.4,5.5,5.7,5.8],
  male: [3.3,3.5,3.8,4.1,4.4,4.7,4.9,5.2,5.4,5.6,5.8,6.0,6.2,6.4],
};

export function getWhoWeightMedian(sex: ReferenceSex, age: number, unit: "weeks" | "months") {
  const values = unit === "weeks" ? weeklyMedianKg[sex] : monthlyMedianKg[sex];
  const index = Math.max(0, Math.min(values.length - 1, Math.floor(age)));
  return values[index];
}

export function getWhoWeightSeries(sex: ReferenceSex, unit: "weeks" | "months") {
  const values = unit === "weeks" ? weeklyMedianKg[sex] : monthlyMedianKg[sex];
  return values.map((medianKg, age) => ({ age, medianKg }));
}
