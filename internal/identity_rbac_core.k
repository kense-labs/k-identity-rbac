namespace identity_rbac_core;
import std;

// Role hierarchy rank: 0=unknown, 1=viewer, 2=editor, 3=admin
inline fn role_rank(role: const u8[:]) -> i64 {
    if role == "viewer" { return 1; }
    if role == "editor" { return 2; }
    if role == "admin" { return 3; }
    return 0;
}

// Minimum role rank required for action: read=1, write=2, delete=3, unknown=0
inline fn action_rank(action: const u8[:]) -> i64 {
    if action == "read" { return 1; }
    if action == "write" { return 2; }
    if action == "delete" { return 3; }
    return 0;
}
