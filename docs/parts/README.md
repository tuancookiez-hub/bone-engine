# Every part of the engine

Written from the code by `python docs/parts.py`. To begin, read the [lessons](../GUIDE.md).

## Beginning, keys and window

- [actions](actions.md): What the player wants to do, in place of keys
- [button](button.md): Buttons and panels in the game, drawn as plain pictures
- [clock](clock.md): Time for the rules
- [clock_ease](clock_ease.md): The usual curves for movement that starts or ends softly, and values that move by themselves
- [clock_now](clock_now.md): The time, in billionths of a second from some beginning, on every system
- [crash](crash.md): What happened when the game stopped by itself, told at its next start; and a quicker start
- [dice](dice.md): Chance and noise
- [film](film.md): Every game that begins with `start` can make a film of itself
- [fingers](fingers.md): Several fingers at once
- [game](game.md): A window with moving pictures in it
- [gestures](gestures.md): What fingers mean
- [keep](keep.md): Gives back what a level brought, and shows files that change on the disk at once
- [keys](keys.md): Keys, mouse buttons and the wheel
- [loading](loading.md): Loads pictures, surfaces, models and sounds beside the game, so that nothing stands still meanwhile
- [pack](pack.md): All files of a game in one, and further packs that come later
- [pads](pads.md): Game pads, up to four
- [quiet](quiet.md): A program without a window
- [replay](replay.md): Recording what the player does, and playing it again
- [save](save.md): What a game keeps between two evenings
- [save_lock](save_lock.md): Save files that are smaller, or that nobody can read or change without the key
- [speed](speed.md): Shows how fast the game goes and what it is made of, in the left upper corner
- [start](start.md): The short way to begin
- [system](system.md): Which system the game runs on
- [thumbs](thumbs.md): A stick and buttons on the screen, for thumbs
- [timeline](timeline.md): Moves any values over time, with events in between
- [window_ask](window_ask.md): What screens there are, and asking for a file with the system's own window
- [window_game](window_game.md): The window, the mouse and what a game pad can shake
- [windows](windows.md): Windows' part of `os.blood`

## 2D

- [camera](camera.md): What is seen of the world
- [curve](curve.md): Soft curves through places, in 2D and 3D
- [effect](effect.md): Your own programs for the graphics card, written in GLSL
- [image](image.md): Images in memory, and how to read them from PNG files
- [image_ase](image_ase.md): Drawings straight from Aseprite (`.aseprite`, `.ase`), without saving them as a sheet first
- [image_pack](image_pack.md): Many images onto few sheets, so that they are drawn in one go
- [lights2](lights2.md): Lamps and shadows in 2D
- [particles](particles.md): Sparks, smoke, rain
- [runner](runner.md): A figure that runs and jumps in 2D, seen from the side
- [shape_free](shape_free.md): Free shapes in 2D
- [shapes](shapes.md): Lines, circles and rectangles, with round corners, rims and soft edges
- [sprite](sprite.md): Sprites
- [sprite_film](sprite_film.md): Moving pictures
- [sprite_run](sprite_run.md): Which sheet the next pictures belong to, and how they are seen
- [sprite_sheet](sprite_sheet.md): Sheets
- [sprite_show](sprite_show.md): One picture of the window, from everything that is to be drawn to the screen
- [tiles](tiles.md): Maps of tiles, of any size
- [tiles_edge](tiles_edge.md): Tiles that choose their own edges
- [tiles_file](tiles_file.md): Maps made with the editors Tiled (`.tmj` or `.json`) and LDtk (`.ldtk`)
- [tiles_kept](tiles_kept.md): Large maps of tiles that stay on the card, in pieces of 64 by 64

## 3D

- [board](board.md): Words and pictures that stand in the 3D world and always face the camera
- [cloth](cloth.md): Cloth
- [decal](decal.md): Pictures that lie on whatever is there
- [glow](glow.md): The last touch on a picture in 3D
- [gltf](gltf.md): Models from glTF 2.0 files, `.glb` or `.gltf`, as Blender writes them
- [gltf_jpeg](gltf_jpeg.md): Images from JPEG files, the usual kind and the one that comes in steps (progressive), grey or in colours
- [gltf_paint](gltf_paint.md): Materials of a glTF file, and the pictures they need
- [gltf_show](gltf_show.md): Models from files, in the short way
- [gltf_write](gltf_write.md): Writes things as a glTF file (`.glb`), which Blender, Godot, Windows and most others open
- [mesh](mesh.md): Shapes in 3D, made of triangles
- [mesh_simpler](mesh_simpler.md): The same shape with fewer triangles, made by the engine, for things that are far away
- [obj](obj.md): Models as `.obj` files, with their `.mtl` file and its pictures beside them
- [packed](packed.md): Pictures that stay packed on the card and take a quarter of the memory
- [particles3](particles3.md): Fire, smoke, rain and dust in 3D
- [pick](pick.md): What lies under the mouse or finger, in 2D and 3D
- [screens](screens.md): Several cameras
- [sheet_surface](sheet_surface.md): Surfaces
- [sky](sky.md): The sky, worked out from where the sun stands
- [solid](solid.md): Solid things in 3D, with a sky, a sun, shadows and lamps
- [solid_hide](solid_hide.md): Leaves out what stands behind walls
- [solid_line](solid_line.md): Lines and boxes in 3D, to see what the rules see
- [solid_ray](solid_ray.md): From a place on the page to a ray into the world, and back
- [space](space.md): Places, turns and the camera in 3D

## Figures

- [skin](skin.md): Figures with bones
- [skin_doll](skin_doll.md): Rag dolls
- [skin_move](skin_move.md): What a figure does
- [skin_reach](skin_reach.md): Heads that look at a place, hands that reach for one, and feet that stand on the ground, whatever the animation does
- [skin_travel](skin_travel.md): The way that lies in an animation itself, and animations of one figure on another

## Physics

- [body](body.md): Simple physics
- [body_ask](body_ask.md): Questions to the bodies
- [body_free](body_free.md): Shapes with up to eight corners, and pills, for the 2D physics and for questions of a game's own
- [body_joint](body_joint.md): Joints in 2D
- [body_near](body_near.md): Which of very many things could touch, through `games.Grid`
- [body_shape](body_shape.md): Circles, boxes and turned boxes
- [body_sleep](body_sleep.md): Bodies in 2D that came to rest and sleep until something comes to them, which costs nearly nothing
- [hull](hull.md): Physics in 3D
- [hull_ask](hull_ask.md): Questions to the bodies in 3D
- [hull_car](hull_car.md): Cars, ready to drive
- [hull_ground](hull_ground.md): Ground that never moves
- [hull_joint](hull_joint.md): Joints in 3D
- [hull_math](hull_math.md): A little more mathematics for bodies in 3D
- [hull_shape](hull_shape.md): The forms a body in 3D can have, and convex shapes made from points
- [hull_walk](hull_walk.md): A character that walks
- [hull_water](hull_water.md): Water that things float in, or sink, by what they weigh and how much room they take
- [show_shapes](show_shapes.md): Shows what the physics feels, over what the game looks like
- [step_back](step_back.md): Going back to an earlier moment of the physics

## Words and menus

- [menu](menu.md): Menus that place themselves, for the mouse, fingers, the keyboard and game pads
- [menu_file](menu_file.md): Menus as small text files that end in `.menu`, made in the editor or by hand
- [menu_more](menu_more.md): More for menus and tools
- [text](text.md): Text with real fonts
- [text_field](text_field.md): A field the player types into
- [text_field_clip](text_field_clip.md): The clipboard of Windows, the Mac, Linux and phones, for words
- [text_field_show](text_field_show.md): Shows a `TextField` and gives it what the player does
- [text_game](text_game.md): Text in a game that begins with `Game.start`
- [text_move](text_move.md): Words that move, and words with lines
- [text_place](text_place.md): Where in a written text its letters stand
- [text_sharp](text_sharp.md): Letters that stay sharp in every size
- [text_write](text_write.md): Writes text
- [words](words.md): The words of a game in several languages
- [words_files](words_files.md): Translations in the two forms that other tools know

## Sound

- [sound](sound.md): Sounds and music, many at once
- [sound_bus](sound_bus.md): Buses
- [sound_desk](sound_desk.md): The game's side of sound
- [sound_ears](sound_ears.md): Sound for headphones
- [sound_game](sound_game.md): Sound in a game that begins with `Game.start`
- [sound_make](sound_make.md): Simple effects, worked out instead of loaded
- [sound_mix](sound_mix.md): The adding up of all voices, in pieces of 256 samples (5 ms)
- [sound_space](sound_space.md): Sounds that come from a place
- [sound_stream](sound_stream.md): Packed songs (Ogg Vorbis and MP3) that are unpacked while they play, a few hundredths of a second ahead
- [sound_wave](sound_wave.md): Sound files
- [sound_windows](sound_windows.md): The way to the loudspeakers, asked for straight from Windows (waveOut), and the thread that keeps it busy

## Entities and rules

- [entities](entities.md): Things and what they have, in the manner of Bevy
- [entities_news](entities_news.md): Who got a part, lost it, or has another value in it than the last time somebody looked
- [entities_wide](entities_wide.md): Rules of the game on all cores
- [family](family.md): Things that hang on other things
- [grid](grid.md): Who is near whom, for very many things that move
- [messages](messages.md): News from one system to others, without either knowing the other
- [mood](mood.md): What a guard does next
- [plan](plan.md): Plans for longer things (behaviour trees)
- [state](state.md): Where the game is

## Finding ways

- [path](path.md): A way around walls
- [path_crowd](path_crowd.md): Many who walk at the same time, each to a place of his own
- [path_find](path_find.md): Ways over the ground of `games/path_ground.blood`, around everything that blocks them now
- [path_ground](path_ground.md): Ground to walk on in 3D, worked out from shapes
- [path_jump](path_jump.md): Jumps, ladders, lifts and doors that take somebody from one place to another without walking
- [path_map](path_map.md): Ways on tile maps, in four or eight directions, with ground that is slower than other ground

## Playing together

- [net](net.md): Playing together over a network
- [net_line](net_line.md): The line to one other computer
- [net_pack](net_pack.md): Messages between computers
- [net_seal](net_seal.md): A line that nobody else can read or change, for players who share a word
- [net_shared](net_shared.md): Values that are the same on all computers
- [net_smooth](net_smooth.md): What moves smoothly although news of it comes only now and then, and one's own moves before the host has answered

## Scenes and tools

- [scene](scene.md): Scenes
- [scene_act](scene_act.md): Made-up clicks and keys, so that a program with buttons can be tried without anybody's mouse
- [scene_bin](scene_bin.md): Files into the bin of Windows, from where they can be taken back
- [scene_flat](scene_flat.md): The 2D things of a scene
- [scene_joint](scene_joint.md): Joints of a scene
- [scene_level](scene_level.md): A scene that is shown
- [scene_mesh](scene_mesh.md): The round shapes a scene can have besides box, ball and floor
- [scene_more](scene_more.md): The words of a scene file for surfaces, lamps, animations, particles, sounds, joints and walkers
- [scene_move](scene_move.md): Animations of the models in a scene
- [scene_place](scene_place.md): Where the things of a scene really stand, after everything they hang on
- [scene_play](scene_play.md): The bodies of a level
- [scene_png](scene_png.md): Writes a picture as a PNG file, not made small
- [scene_read](scene_read.md): Scene files, read
- [scene_sound](scene_sound.md): Sounds that stand in a scene
- [scene_stuff](scene_stuff.md): Particles that stand in a scene
- [scene_time](scene_time.md): Animations over time for the things of a scene, as the editor makes them
- [scene_ui](scene_ui.md): Panels, buttons, fields and lists for tools and menus
- [scene_ui_colour](scene_ui_colour.md): Choosing a colour
- [scene_ui_field](scene_ui_field.md): Fields to write in, numbers to drag, sliders and boxes to tick
- [scene_ui_list](scene_ui_list.md): Lists that roll, choices and menus
- [scene_walk](scene_walk.md): Walkers
- [scene_world](scene_world.md): The world of a scene
- [scene_write](scene_write.md): Scene files, written

## Phones

- [java](java.md): Android's Java for kits, from the game's own thread
- [objc](objc.md): Objective-C for kits on the iPhone, from the game's own thread
- [phone_box](phone_box.md): Phones
- [phone_feel](phone_feel.md): What only a phone has
- [phone_looks](phone_looks.md): How much a phone is asked to draw
- [phone_mark](phone_mark.md)
- [phone_remind](phone_remind.md): Reminders that come when the game is closed
- [phone_typing](phone_typing.md): The keyboard on the screen, and the clipboard of phones
- [phone_view](phone_view.md): A game inside a page of an app, with the app's own menus around it

## Everything else

- [android_door](android_door.md): How a game begins on Android, and what Android's own thread tells it
- [blocks](blocks.md): A world of blocks on a grid, to build in and to dig in
- [far_world](far_world.md): Worlds many kilometres wide
- [figure_made](figure_made.md): Figures with bones that are put together in code, without a file
- [figure_person](figure_person.md): A simple person, made in code, to try a game with before there is a real one
- [font](font.md): A font file (.ttf, .otf, .ttc), read by hand
- [ground_made](ground_made.md): Ground to raise, lower and paint, while the game runs or in a tool of your own
- [iphone](iphone.md): The iPhone's part of `os.blood`, as far as the game's own thread asks
- [iphone_door](iphone_door.md): How a game begins on the iPhone, and what the iPhone's own thread tells it
- [iphone_feel](iphone_feel.md): The iPhone's part of `phone_feel.blood`
- [lamps_more](lamps_more.md): Lamps with a size, lamps that throw a picture, fog with a shape, bounced light, glass that bends, and skies with real brightness
- [live](live.md): Changing the rules while the game runs
- [microphone](microphone.md): Listening, for games that are played by voice or that let players talk
- [moves_file](moves_file.md): Animations wired up as boxes and ways between them, in a small text file that ends in `.moves`
- [os](os.md): Everything that the engine asks the system for goes through the few functions of this file
- [puppet](puppet.md): Figures with bones in 2D, made of pieces
- [screen_reader](screen_reader.md): Words for players who use a screen reader, such as NVDA or Narrator
- [sea](sea.md): Rain, snow, dust, sparks, plankton
- [shaders](shaders.md)
- [shaders_metal](shaders_metal.md)
- [speak](speak.md): The system's own voice reads something out
- [still](still.md): Things that never move
- [video](video.md): Films inside a game
- [vulkan](vulkan.md): The graphics card, spoken to directly through Vulkan
- [web](web.md): Fetching something from the web, beside the game
- [web_door](web_door.md): The browser
