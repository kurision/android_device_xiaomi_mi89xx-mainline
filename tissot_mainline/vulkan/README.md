# Vulkan driver for Adreno 506

`vulkan.freedreno.so` is Turnip from Mesa with Adreno 5xx support by hiru and
duckyduckg, from
<https://github.com/me-cafebabe-aosp-mainline/android_external_mesa/pull/4>
(head `2594c97e32ee`, on Mesa 26.2.3), plus fixes for Adreno 506:
per-GPU values of `RB_CCU_CNTL` and `SP_DBG_ECO_CNTL`, the workarounds the
kernel sets in `RB_DBG_ECO_CNTL` and `VPC_DBG_ECO_CNTL`, the register limit of
compute shaders with barriers, the maximum tile height, and framebuffers of
more than 32 layers.

It is built apart from `external/mesa`, whose OpenGL driver is a newer Mesa
that these changes do not apply to. OpenGL stays the default for the screen and
for apps, see `device.mk`.

The kernel switches the GPU to other work only between two submits. The driver
therefore sends command buffers with compute work one by one, on the lowest
priority ring, so that a long list of them does not freeze the screen. A single
command buffer with many dispatches, or one long dispatch, still can.
