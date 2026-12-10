# Benchmarking, Verification and Rollback

Read before measuring performance or accepting and rolling back a network change.

## 8. Benchmark Before And After

Use at least two layers:

1. `iperf3` for network capacity.
2. The real protocol/workload, such as concurrent SMB transfers.

One 1 GbE peer cannot prove a 2.5 GbE uplink. Use several simultaneous peers or one faster peer.

Requirements:

- bind tests to the intended source/address;
- use one server port per simultaneous `iperf3` client;
- start temporary servers and record exact PIDs;
- create uniquely named temporary workload files;
- remove every PID, address, route, rule and file afterward;
- record throttling, errors and application impact;
- distinguish direct-L2 throughput from routed/VLAN throughput.

## 9. Verify And Roll Back

After every apply:

- endpoint has expected IP and physical speed;
- management default route is unchanged;
- source policy route is symmetric;
- approved clients reach the service;
- critical applications remain healthy;
- no unexpected USB/link resets or throttling occurred;
- configuration management reports `changed=0` on a second run.

Rollback order:

1. deactivate the secondary endpoint profile;
2. restore the previous switch-port native network and link setting;
3. remove the new reservation/network only after clients are gone;
4. confirm management, applications and L2 services;
5. preserve diagnostic evidence in private documentation.
