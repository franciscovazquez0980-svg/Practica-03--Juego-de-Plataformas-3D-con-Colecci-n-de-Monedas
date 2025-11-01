extends CharacterBody3D

# --- ¡Valores ajustados! ---
const SPEED = 180.0
const JUMP_VELOCITY = 20.0
# -------------------------

# --- Variables
@onready var spring_arm: SpringArm3D = $SpringArm3D
@export var MOUSE_SENSITIVITY: float = 0.2
@onready var model: Node3D = $AuxScene
@onready var anim_player: AnimationPlayer = $AuxScene/AnimationPlayer

# Variable para contar monedas
var coin_count: int = 0
var initial_position: Vector3

# --- Nombres de Animaciones (Corregidos) ---
const ANIM_IDLE = "LookingDown"  # O usa "Walking" si prefieres
const ANIM_RUN = "Running"
const ANIM_JUMP = "Jumping" # ¡Confirmado que este es el nombre!
# ---------------------------------------------------
func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	initial_position = global_position

func _unhandled_input(event: InputEvent):
	if event is InputEventMouseMotion:
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			spring_arm.rotate_y(deg_to_rad(-event.relative.x * MOUSE_SENSITIVITY))
			
	if event.is_action_pressed("ui_cancel"):
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _physics_process(delta: float) -> void:
	# Añadir gravedad
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Manejar Salto (Usa "salto")
	if Input.is_action_just_pressed("salto") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		play_animation(ANIM_JUMP)

	# Obtener la dirección del input (Usa tus acciones)
	# (izquierda, derecha, adelante, atras)
	var input_dir := Input.get_vector("izquierda", "derecha", "adelante", "atras")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()

	# Lógica de movimiento y animación
	if is_on_floor():
		if direction:
			# --- Movimiento ---
			velocity.x = direction.x * SPEED
			velocity.z = direction.z * SPEED
			
			# --- Rotación del Modelo (Con -direction para no ir al revés) ---
			model.look_at(global_position - direction)
			
			# --- Animación ---
			play_animation(ANIM_RUN)
		else:
			# --- Detenerse ---
			velocity.x = move_toward(velocity.x, 0, SPEED)
			velocity.z = move_toward(velocity.z, 0, SPEED)
			
			# --- Animación ---
			play_animation(ANIM_IDLE)

	move_and_slide()


# --- Función para Reproducir Animación ---
func play_animation(anim_name: String):
	# Comprobamos si anim_player existe antes de usarlo (evita crasheos)
	if anim_player and anim_player.current_animation != anim_name:
		anim_player.play(anim_name)


# --- Función Recolectar Moneda ---
func add_coin():
	coin_count += 1
	print("Monedas recolectadas: ", coin_count)
	# Aquí puedes añadir un sonido, actualizar una UI, etc.
