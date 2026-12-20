import std;
import identity_rbac from "..";

fn main() {
    // 01: editor can read/write, admin can delete
    let r1 = identity_rbac::permits("alice", "editor", "doc:1", "write", false);
    assert(r1.ok && r1.allowed && r1.role_level == 2);
    let r2 = identity_rbac::permits("root", "admin", "doc:1", "delete", false);
    assert(r2.ok && r2.allowed && r2.role_level == 3);

    // 02: diagnostics for insufficient privilege, unknown role, suspended principal
    let e1 = identity_rbac::permits("bob", "viewer", "doc:1", "write", false);
    assert(!e1.ok && !e1.allowed && e1.rc == 3 && identity_rbac::rbac_diagnostic(e1.rc) == "insufficient_role_privilege");
    let e2 = identity_rbac::permits("eve", "guest", "doc:1", "read", false);
    assert(!e2.ok && e2.rc == 1 && identity_rbac::rbac_diagnostic(e2.rc) == "unknown_principal_or_role_denied");
    let e3 = identity_rbac::permits("alice", "admin", "doc:1", "read", true);
    assert(!e3.ok && e3.rc == 1);

    // 03: viewer read boundary
    let r3 = identity_rbac::permits("bob", "viewer", "doc:1", "read", false);
    assert(r3.ok && r3.allowed);
    // diagnostic coverage
    assert(identity_rbac::rbac_diagnostic(0) == "ok");
    assert(identity_rbac::rbac_diagnostic(1) == "unknown_principal_or_role_denied");
    assert(identity_rbac::rbac_diagnostic(2) == "invalid_resource_or_action");
    assert(identity_rbac::rbac_diagnostic(3) == "insufficient_role_privilege");
    assert(identity_rbac::rbac_diagnostic(99) == "unknown_rbac_error");
    assert(identity_rbac::rbac_diagnostic(-1) == "unknown_rbac_error");
    // edge coverage
    let e4 = identity_rbac::permits("alice", "admin", "doc:1", "purge", false);
    assert(!e4.ok && e4.rc == 2 && identity_rbac::rbac_diagnostic(e4.rc) == "invalid_resource_or_action");
    print("E2E OK");
}
