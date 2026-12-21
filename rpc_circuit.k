namespace rpc_circuit;
import std;
import .internal.rpc_circuit_core;

struct CircuitBreaker {
    state:              i64 = 0, // 0=CLOSED, 1=OPEN, 2=HALF_OPEN
    fail_threshold:     i64 = 3,
    cooldown_ms:        i64 = 1000,
    half_open_max:      i64 = 1,
    failures:           i64 = 0,
    half_open_inflight: i64 = 0,
    open_until_ms:      i64 = 0,
}

struct BreakerDecision {
    ok:    bool = false,
    rc:    i64  = 0,
    state: i64  = 0,
    probe: bool = false,
}

inline fn new_breaker(fail_threshold: i64, cooldown_ms: i64, half_open_max: i64) -> CircuitBreaker {
    var ft = if fail_threshold < 1 { 1 } else { fail_threshold };
    var cd = if cooldown_ms < 1 { 1 } else { cooldown_ms };
    var hm = if half_open_max < 1 { 1 } else { half_open_max };
    return CircuitBreaker { fail_threshold: ft, cooldown_ms: cd, half_open_max: hm, .. };
}

inline fn circuit_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_timestamp"; }
    if rc == 2 { return "circuit_open_rejected"; }
    if rc == 3 { return "half_open_probe_limit_reached"; }
    return "unknown_circuit_error";
}

inline fn record_outcome(cb: CircuitBreaker&, success: bool, now_ms: i64) {
    if success {
        cb.failures = 0;
        cb.half_open_inflight = 0;
        cb.state = 0;
        return;
    }
    cb.failures += 1;
    if cb.state == 2 || rpc_circuit_core::should_trip(cb.failures, cb.fail_threshold) {
        cb.state = 1;
        cb.half_open_inflight = 0;
        cb.open_until_ms = now_ms + cb.cooldown_ms;
    }
}

inline fn allow_call(cb: CircuitBreaker&, now_ms: i64) -> BreakerDecision {
    if now_ms < 0 {
        return BreakerDecision { ok: false, rc: 1, state: cb.state, probe: false };
    }
    if cb.state == 0 {
        return BreakerDecision { ok: true, rc: 0, state: 0, probe: false };
    }
    if cb.state == 1 {
        if now_ms >= cb.open_until_ms {
            cb.state = 2;
            cb.half_open_inflight = 1;
            return BreakerDecision { ok: true, rc: 0, state: 2, probe: true };
        }
        return BreakerDecision { ok: false, rc: 2, state: 1, probe: false };
    }
    // HALF_OPEN
    if cb.half_open_inflight >= cb.half_open_max {
        return BreakerDecision { ok: false, rc: 3, state: 2, probe: false };
    }
    cb.half_open_inflight += 1;
    return BreakerDecision { ok: true, rc: 0, state: 2, probe: true };
}
