# Build Vein in Blood, pinned and without forking its UI package

Vein is a desktop Git client written in Blood, a pre-alpha language that makes no compatibility promises between versions. We accept that risk: the compiler is pinned to 0.0.28 and upgraded deliberately. When `pkg/ui` lacks something we need, we work around it in Vein or cut the feature, and report the gap to Blood. We do not maintain a fork of `pkg/ui`, because keeping one in step with a moving pre-alpha toolkit would cost more than the workarounds.
