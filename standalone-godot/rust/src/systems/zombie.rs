use godot::classes::Node3D;
use godot::prelude::*;

pub struct Zombie {
    pub node: Gd<Node3D>,
    pub health: f32,
    pub speed: f32,
    pub attack_clock: f64,
}
