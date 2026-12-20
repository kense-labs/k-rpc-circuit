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
    // diagnostic coverage
    assert(rpc_circuit::circuit_diagnostic(0) == "ok");
    assert(rpc_circuit::circuit_diagnostic(1) == "invalid_timestamp");
    assert(rpc_circuit::circuit_diagnostic(2) == "circuit_open_rejected");
    assert(rpc_circuit::circuit_diagnostic(3) == "half_open_probe_limit_reached");
    assert(rpc_circuit::circuit_diagnostic(99) == "unknown_circuit_error");
    assert(rpc_circuit::circuit_diagnostic(-1) == "unknown_circuit_error");
    // edge coverage
    var cb2 = rpc_circuit::new_breaker(1, 100, 2);
    rpc_circuit::record_outcome(cb2, false, 10);
    let p_a = rpc_circuit::allow_call(cb2, 110);
    assert(p_a.ok && p_a.state == 2 && p_a.probe);
    let p_b = rpc_circuit::allow_call(cb2, 111);
    assert(p_b.ok && p_b.state == 2 && p_b.probe && cb2.half_open_inflight == 2);
    print("E2E OK");
}
