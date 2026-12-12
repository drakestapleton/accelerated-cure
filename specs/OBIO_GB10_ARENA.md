# OBIO GB10 Silicon Arena & Exact NVFP4 Oncology Tensor Specification

- **Target Hardware:** NVIDIA Grace-Blackwell GB10 (`sm_121`, 48 SMs, 384 warps, 128 GB unified LPDDR5X) via resident Pure-Omega VFIO holder (`omega-vfio-compute-32g-v6`, `/dev/vfio/20`, zero `nvidia.ko`, zero user-space CUDA).
- **IPC Transport:** Lock-free `2 MiB` shared-memory mailbox `/tmp/omega_vfio_kern.shm` (`KRN_MAGIC = 5714301938159472177`, serialized under `/tmp/omega_vfio_ipc.lock` + `~/handoffs/BOARD.md` `CLAIM`/`RELEASE`).

## 1. Strictly Disjoint Coherent & L2-Cached Arena Slices (`0x08000000` + `0x0E000000`)

On `omega-vfio-compute-32g-v6`, `VA_COMP = 0x1000000000`, `persist_va = 0x1006840000` (`+104.25 MiB`), and the GMMU uncached coherent boundary is `GM_LO_UNCACHED = 128 * 2 MiB = 256.0 MiB` (`persist_off < 151.75 MiB = 0x097C0000`).

| Region | Offset (from persistent base VA) | Size | Cache Mode & Purpose |
|---|---|---|---|
| Prior lanes (untouched) | `0x0A000000`, `0x0C000000`, `0x0D000000` | Disjoint | Reserved for other Spark lanes; NEVER written by `accelerated-cure` |
| **`OBIO_SLICE_OFF`** | **`0x08000000` (`134,217,728 B`)** | **`4.00 MiB` (`0x00400000`)** | **Hardware CPU-GPU Uncached Coherent (`232.25..236.25 MiB < 256 MiB`)**: holds `A_nv4`, `S_A`, `B_nv4`, `S_B`, `C_f32`, and Stage 2 `pos`/`neg`/`zero` silicon controls with zero stale L2 reads |
| **`OBIO_SP_CACHED_OFF`** | **`0x0E000000` (`234,881,024 B`)** | **`512 KiB` (`0x00080000`)** | **24 MiB L2-Cached (`328.25 MiB > 256 MiB`)**: `8,192 x 64 B` real oncology 2:4-sparse `NVFP4 E2M1` tiles for full-speed 48-SM `OMMA.SF.SP.168128` sweep |

## 2. Exact Zero-Quantization-Loss Encoding (`[-4 .. +4]` <-> `E2M1 x 2.0`)

With `UE4M3` scale `0x40` (`2.0`), Blackwell hardware `E2M1` nibbles `{0x0, 0x1, 0x2, 0x3, 0x4, 0x9, 0xA, 0xB, 0xC}` encode exact signed integers `{0, +1, +2, +3, +4, -1, -2, -3, -4}` with **zero rounding error**. Every `C_f32[m, n]` produced by `OMMA.SF.16864.F32.E2M1.E2M1.UE4M3.4X` is an exact integer `<= 128 * 16 = 2,048` (well inside FP32's exact 24-bit integer range `16,777,216`), guaranteeing `gpu_vs_cpu_parity_diffs = 0`.
