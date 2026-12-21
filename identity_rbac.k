namespace identity_rbac;
import std;
import .internal.identity_rbac_core;

struct RbacDecision {
    ok:         bool = false,
    rc:         i64  = 0,
    allowed:    bool = false,
    role_level: i64  = 0,
}

inline fn rbac_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "unknown_principal_or_role_denied"; }
    if rc == 2 { return "invalid_resource_or_action"; }
    if rc == 3 { return "insufficient_role_privilege"; }
    return "unknown_rbac_error";
}

inline fn permits(
    principal: const u8[:],
    role:      const u8[:],
    resource:  const u8[:],
    action:    const u8[:],
    suspended: bool,
) -> RbacDecision {
    let r_rank = identity_rbac_core::role_rank(role);
    if principal.len == 0 || r_rank == 0 || suspended {
        return RbacDecision { ok: false, rc: 1, allowed: false, role_level: r_rank };
    }
    let req_rank = identity_rbac_core::action_rank(action);
    if resource.len == 0 || req_rank == 0 {
        return RbacDecision { ok: false, rc: 2, allowed: false, role_level: r_rank };
    }
    if r_rank >= req_rank {
        return RbacDecision { ok: true, rc: 0, allowed: true, role_level: r_rank };
    }
    return RbacDecision { ok: false, rc: 3, allowed: false, role_level: r_rank };
}
