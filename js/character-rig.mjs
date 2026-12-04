/** Visibility gate for skinned actors. */
export function markActorVisibleWhenReady(actor) {
  if (actor._visibleReady) return;
  if (actor._meshy) {
    actor._visibleReady = true;
    if (actor.root) actor.root.visible = true;
    return;
  }
  const idle = actor.actions?.idle;
  if (!idle) {
    actor._visibleReady = true;
    if (actor.root) actor.root.visible = true;
    return;
  }
  if (idle.getEffectiveWeight() > 0.35) {
    actor._visibleReady = true;
    actor.root.visible = true;
  }
}

function locomotionActive(actor) {
  if (actor.current !== "walk" && actor.current !== "run") return false;
  const act = actor.actions?.[actor.current];
  return (act?.getEffectiveWeight?.() ?? 0) > 0.28;
}

/** Add breathing, nods and hand gestures on top of the idle rig. */
export function updateProcedural(actor, dt, _playerPos, talking) {
  if (!actor._meshy || !actor._proc) return;
  if (locomotionActive(actor)) return;

  const t = performance.now() * 0.001;
  const { bones, rest } = actor._proc;
  const gesturing = actor._gestureUntil > performance.now();
  const target = gesturing ? Math.max(0, Math.min(1, (actor._gestureUntil - performance.now()) / 125)) : talking ? 0.45 : 0;
  actor._gestureWeight = (actor._gestureWeight || 0) + (target - (actor._gestureWeight || 0)) * Math.min(1, dt * 12);
  const weight = actor._gestureWeight;
  const breath = Math.sin(t * 2.1) * 0.014;
  const sway = Math.sin(t * 0.85) * 0.01;

  if (bones.spine && rest.spineX !== undefined) {
    bones.spine.rotation.x = rest.spineX + breath;
  }
  if (bones.spine1 && rest.spine1X !== undefined) {
    bones.spine1.rotation.x = rest.spine1X + breath * 0.65;
  }
  if (bones.head && rest.headX !== undefined) {
    bones.head.rotation.x = rest.headX + sway - 0.03 + weight * Math.sin(t * 6.7) * 0.13;
  }
  if (weight > 0.002 || actor._gestureArmActive) {
    if (bones.rightArm && rest.rightArmX !== undefined) {
      bones.rightArm.rotation.x = rest.rightArmX - weight * (0.62 + 0.18 * Math.sin(t * 7.5));
      bones.rightArm.rotation.z = rest.rightArmZ + weight * 0.18;
    }
    if (bones.rightForeArm && rest.rightForeArmX !== undefined) {
      bones.rightForeArm.rotation.x = rest.rightForeArmX - weight * (0.65 + 0.37 * Math.sin(t * 6));
    }
    actor._gestureArmActive = weight > 0.002;
  }
}
