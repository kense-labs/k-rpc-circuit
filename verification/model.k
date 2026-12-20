import std;
import rpc_circuit from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let nows = [-1, 100, 599, 600, 700];
    for st in 3 {
        for ni in 5 {
            for inf in 2 {
                var cb = rpc_circuit::new_breaker(2, 500, 1);
                cb.state = st;
                cb.open_until_ms = 600;
                cb.half_open_inflight = inf;
                let r = rpc_circuit::allow_call(cb, nows[ni]);
                let exp = nows[ni] >= 0 && (
                    st == 0 ||
                    (st == 1 && nows[ni] >= 600) ||
                    (st == 2 && inf < 1)
                );
                let post = if exp {
                    r.rc == 0 && (if st == 0 { r.state == 0 && !r.probe } else { r.state == 2 && r.probe })
                } else {
                    r.rc != 0 && !r.probe
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
