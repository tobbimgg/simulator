use godot::classes::{
    INode3D, Camera3D, CapsuleMesh, CanvasLayer, Input, Label, MeshInstance3D,
    Node3D, PlaneMesh,
};
use godot::prelude::*;

mod systems;

struct ZombieSurvivalExtension;

#[gdextension]
unsafe impl ExtensionLibrary for ZombieSurvivalExtension {}

#[derive(GodotClass)]
#[class(init, base = Node3D)]
struct GameRoot {
    base: Base<Node3D>,
    player: Option<Gd<Node3D>>,
    camera: Option<Gd<Camera3D>>,
    hud: Option<Gd<Label>>,
    zombies: Vec<systems::zombie::Zombie>,
    wave: i32,
    remaining_to_spawn: i32,
    spawn_clock: f64,
    fire_clock: f64,
    health: f32,
    kills: i32,
    wave_pause: f64,
}

#[godot_api]
impl INode3D for GameRoot {
    fn ready(&mut self) {
        self.build_world();
        self.spawn_player();
        self.build_hud();
        self.begin_wave();
        godot_print!("Zombie Survival Rust runtime initialized");
    }

    fn physics_process(&mut self, delta: f64) {
        self.update_player(delta);
        self.update_combat(delta);
        self.update_zombies(delta);
        self.update_waves(delta);
        self.refresh_hud();
    }
}

impl GameRoot {
    fn build_world(&mut self) {
        let floor_mesh = PlaneMesh::new_gd();
        floor_mesh.set_size(Vector2::new(100.0, 100.0));
        let floor = MeshInstance3D::new_alloc();
        floor.set_mesh(&floor_mesh.clone().upcast());
        floor.set_position(Vector3::new(0.0, -0.05, 0.0));
        self.base_mut().add_child(&floor);

        // Low-poly blockout cover. Art assets and collision are added in later milestones.
        for i in 0..10 {
            let block_mesh = godot::classes::BoxMesh::new_gd();
            block_mesh.set_size(Vector3::new(4.0, 2.5, 4.0));
            let block = MeshInstance3D::new_alloc();
            block.set_mesh(&block_mesh.clone().upcast());
            let x = ((i % 5) as f32 - 2.0) * 15.0;
            let z = ((i / 5) as f32 - 0.5) * 24.0 - 12.0;
            block.set_position(Vector3::new(x, 1.25, z));
            self.base_mut().add_child(&block);
        }
    }

    fn spawn_player(&mut self) {
        let player = Node3D::new_alloc();
        player.set_name("Survivor");
        let body_mesh = CapsuleMesh::new_gd();
        body_mesh.set_radius(0.42);
        body_mesh.set_height(1.8);
        let body = MeshInstance3D::new_alloc();
        body.set_mesh(&body_mesh.clone().upcast());
        body.set_position(Vector3::new(0.0, 0.9, 0.0));
        player.add_child(&body);

        let camera = Camera3D::new_alloc();
        camera.set_position(Vector3::new(0.0, 3.0, 7.0));
        camera.set_rotation(Vector3::new(-0.32, 0.0, 0.0));
        camera.set_current(true);
        player.add_child(&camera);

        self.base_mut().add_child(&player);
        self.player = Some(player);
        self.camera = Some(camera);
    }

    fn build_hud(&mut self) {
        let mut layer = CanvasLayer::new_alloc();
        let mut label = Label::new_alloc();
        label.set_position(Vector2::new(20.0, 20.0));
        label.set_text("ZOMBIE SURVIVAL  |  WAVE 1  |  HP 100");
        layer.add_child(&label);
        self.base_mut().add_child(&layer);
        self.hud = Some(label);
    }

    fn update_player(&mut self, delta: f64) {
        let Some(player) = self.player.as_mut() else { return; };
        let input = Input::singleton();
        let movement = input.get_vector(
            "move_left",
            "move_right",
            "move_forward",
            "move_back",
        );
        let direction = Vector3::new(movement.x, 0.0, movement.y);
        let mut position = player.get_position();
        position += direction * (5.0 * delta as f32);
        player.set_position(position);
    }

    fn update_combat(&mut self, delta: f64) {
        self.fire_clock = (self.fire_clock - delta).max(0.0);
        if !Input::singleton().is_action_pressed("fire") || self.fire_clock > 0.0 {
            return;
        }
        self.fire_clock = 0.24;

        let Some(player) = self.player.as_ref() else { return; };
        let player_position = player.get_position();
        let mut closest: Option<(usize, f32)> = None;
        for (index, zombie) in self.zombies.iter().enumerate() {
            let distance = player_position.distance_to(zombie.node.get_position());
            if distance < 28.0 && closest.map_or(true, |(_, best)| distance < best) {
                closest = Some((index, distance));
            }
        }
        if let Some((index, _)) = closest {
            if let Some(zombie) = self.zombies.get_mut(index) {
                zombie.health -= 34.0;
                if zombie.health <= 0.0 {
                    zombie.node.queue_free();
                    self.kills += 1;
                }
            }
        }
        self.zombies.retain(|z| z.health > 0.0);
    }

    fn update_zombies(&mut self, delta: f64) {
        let Some(player) = self.player.as_ref() else { return; };
        let target = player.get_position();
        for zombie in &mut self.zombies {
            let mut position = zombie.node.get_position();
            let mut direction = target - position;
            direction.y = 0.0;
            let distance = direction.length();
            if distance > 1.35 {
                position += direction.normalized() * (zombie.speed * delta as f32);
                zombie.node.set_position(position);
            } else {
                zombie.attack_clock -= delta;
                if zombie.attack_clock <= 0.0 {
                    self.health = (self.health - 7.0).max(0.0);
                    zombie.attack_clock = 1.0;
                }
            }
        }
    }

    fn update_waves(&mut self, delta: f64) {
        if self.remaining_to_spawn > 0 {
            self.spawn_clock -= delta;
            if self.spawn_clock <= 0.0 && self.zombies.len() < 12 {
                self.spawn_zombie();
                self.remaining_to_spawn -= 1;
                self.spawn_clock = 0.8;
            }
        } else if self.zombies.is_empty() {
            self.wave_pause += delta;
            if self.wave_pause >= 3.0 {
                self.begin_wave();
            }
        }
        if self.health <= 0.0 {
            self.health = 100.0;
            self.kills = 0;
            self.wave = 0;
            for mut zombie in self.zombies.drain(..) {
                zombie.node.queue_free();
            }
            self.begin_wave();
        }
    }

    fn spawn_zombie(&mut self) {
        let angle = (self.wave as f32 * 1.7 + self.remaining_to_spawn as f32 * 2.1).sin();
        let distance = 22.0 + (self.remaining_to_spawn % 5) as f32 * 1.8;
        let player_position = self.player.as_ref().map(|p| p.get_position()).unwrap_or(Vector3::ZERO);
        let spawn = player_position + Vector3::new(angle.cos() * distance, 0.0, angle.sin() * distance);
        let mesh = CapsuleMesh::new_gd();
        mesh.set_radius(0.43);
        mesh.set_height(1.75);
        let node = Node3D::new_alloc();
        let visual = MeshInstance3D::new_alloc();
        visual.set_mesh(&mesh.clone().upcast());
        visual.set_position(Vector3::new(0.0, 0.88, 0.0));
        node.add_child(&visual);
        node.set_position(spawn);
        self.base_mut().add_child(&node);
        self.zombies.push(systems::zombie::Zombie {
            node,
            health: 90.0 + self.wave as f32 * 10.0,
            speed: 2.3 + self.wave as f32 * 0.06,
            attack_clock: 0.5,
        });
    }

    fn begin_wave(&mut self) {
        self.wave += 1;
        self.remaining_to_spawn = (10 + self.wave * 3).min(36);
        self.spawn_clock = 0.5;
        self.wave_pause = 0.0;
    }

    fn refresh_hud(&mut self) {
        if let Some(label) = self.hud.as_mut() {
            let text = format!(
                "ZOMBIE SURVIVAL  |  WAVE {}  |  HP {}  |  KILLS {}  |  ZOMBIES {}",
                self.wave,
                self.health as i32,
                self.kills,
                self.remaining_to_spawn + self.zombies.len() as i32
            );
            label.set_text(&GString::from(text.as_str()));
        }
    }
}
