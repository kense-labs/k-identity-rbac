import std;
import identity_rbac from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let roles = ["guest", "viewer", "editor", "admin"];
    let actions = ["read", "write", "delete", "bad"];
    for ri in 4 {
        for ai in 4 {
            for susp in 2 {
                let r = identity_rbac::permits("u1", roles[ri], "res:1", actions[ai], susp == 1);
                let exp = ri > 0 && ai < 3 && susp == 0 && ri >= (ai + 1);
                let post = if exp {
                    r.rc == 0 && r.allowed && r.role_level == ri
                } else {
                    r.rc != 0 && !r.allowed
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
