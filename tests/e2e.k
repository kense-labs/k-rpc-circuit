import std;
import rpc_circuit from "..";

fn main() {
    // 01: trip to OPEN after 2 failures, reject during cooldown, probe at deadline, recover to CLOSED
    var cb = rpc_circuit::new_breaker(2, 500, 1);
    assert(rpc_circuit::allow_call(cb, 100).ok);
    rpc_circuit::record_outcome(cb, false, 100);
    rpc_circuit::record_outcome(cb, false, 110);
    assert(cb.state == 1);

    let e1 = rpc_circuit::allow_call(cb, 609);
    assert(!e1.ok && e1.rc == 2 && rpc_circuit::circuit_diagnostic(e1.rc) == "circuit_open_rejected");
    let p1 = rpc_circuit::allow_call(cb, 610);
    assert(p1.ok && p1.state == 2 && p1.probe);

    // 02: second concurrent probe rejected while half-open
    let e2 = rpc_circuit::allow_call(cb, 615);
    assert(!e2.ok && e2.rc == 3 && rpc_circuit::circuit_diagnostic(e2.rc) == "half_open_probe_limit_reached");
    let e3 = rpc_circuit::allow_call(cb, -1);
    assert(!e3.ok && e3.rc == 1 && rpc_circuit::circuit_diagnostic(e3.rc) == "invalid_timestamp");

    // 03: success restores CLOSED
    rpc_circuit::record_outcome(cb, true, 620);
    let r2 = rpc_circuit::allow_call(cb, 625);
    assert(r2.ok && r2.state == 0 && !r2.probe);
    print("E2E OK");
}
