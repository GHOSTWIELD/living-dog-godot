# Living Dog for Godot 4 (free)

A dog drawn entirely in code. It breathes, blinks, wags its tail and hops when you pet it. No sprite sheets.
MIT license: use it in free or paid games.

![Three dogs breathing, wagging and being petted](preview.gif)

[Play the demo in your browser](https://ghostwield.itch.io/living-dog-godot)

## Use it
1. Copy `addons/living_dog` into your project. There is no plugin to turn on.
2. Add a **LivingDog** node to your scene. It moves in the editor too.
3. Pick the fur colors in the Inspector.

```gdscript
@onready var dog: LivingDog = $LivingDog

func _ready() -> void:
	dog.petted.connect(func(): print("Good dog!"))

func _on_hungry() -> void:
	dog.happiness = 0.2   # the tail drops and slows down
```

| | |
|---|---|
| `happiness` | 0 to 1. Changes the tail and the ear |
| `fur`, `fur_dark`, `muzzle` | Colors |
| `face_left` | Turns the dog around |
| `click_to_pet` | Petting by click or tap. Turn it off and call `pet()` yourself |
| `petted` | Signal, sent when the dog is petted |

Run the project to see the demo. Made and tested with Godot 4.6.

## Need more?
The [Virtual Pet Starter Kit](https://ghostwield.itch.io/virtual-pet-starter-kit) (paid) adds 6 breeds, 8 poses, walking, tricks, outfits, five needs and saving.

Do you code with a dog? We also make [laptop stickers](https://ghostwield-shop.fourthwall.com/?utm_source=github&utm_medium=readme&utm_campaign=stickers_jan27).

Made with the help of AI tools.
