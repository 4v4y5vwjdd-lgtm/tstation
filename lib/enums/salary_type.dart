enum SalaryType{
  daily(1, 'daily'),
  hourly(2, 'hourly');
  const SalaryType(this.id, this.label);
  final String label;
  final int id;
}