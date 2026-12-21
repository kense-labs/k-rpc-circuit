namespace rpc_circuit_core;
import std;

// State: 0=CLOSED, 1=OPEN, 2=HALF_OPEN
inline fn should_trip(failures: i64, threshold: i64) -> bool {
    return failures >= threshold;
}
