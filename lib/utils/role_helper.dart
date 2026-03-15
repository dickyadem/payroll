const Map<String, int> _roleLevel = {
  'employee': 1,
  'finance': 2,
  'hr_staff': 3,
  'manager': 4,
  'admin': 5,
};

int getRoleLevel(String role) => _roleLevel[role.toLowerCase()] ?? 0;

bool hasRoleOrHigher(String userRole, String requiredRole) {
  if (userRole.toLowerCase() == 'admin') return true;
  return getRoleLevel(userRole) >= getRoleLevel(requiredRole);
}

bool hasAnyRole(String userRole, List<String> roles) {
  if (userRole.toLowerCase() == 'admin') return true;
  return roles.any((r) => r.toLowerCase() == userRole.toLowerCase());
}

const List<String> allRoles = [
  'employee',
  'finance',
  'hr_staff',
  'manager',
  'admin',
];
