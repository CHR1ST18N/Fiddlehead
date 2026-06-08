class_name PlayerState extends State
#List of all PlayerStates the States inherents from
const IDLE = "Idle"
const RUNNING = "Running"
const JUMPING = "Jumping"
const FALLING = "Falling"
const PROPELLORING = "Propelloring"
const CLIMBING = "Climbing"
const GRAPPLING = "Grappling"
const BOUNCING = "Bouncing"
const SWINGING = "Swinging"
const GROWING = "Growing"
const STANDING = "Standing"
const EMERGING = "Emerging"
var player: Player

#Makes sure the state know which player to pick to apply to.
func _ready() -> void:
	await owner.ready
	player = owner as Player
	assert(player != null, "The PlayerState state type must be used only in the player scene. 
	It needs the owner to be a Player node." )
