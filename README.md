### Synopsis

Intended to be a demo of the use of The Game Platform's Native API. This demo program simply draws the text "Hello, world!" on the
screen.

### Basic Structure

```
----------    -----------
|Start.rb| <- |TTFont.so|
----------    -----------
    |
-----------------
| Game Platform |
-----------------
```

This projects compiles a runtime binary called `TTFont.so` and it's loaded using `load_native` by `Start.rb`.

The `Rakefile` implements the build system and can be used to generate new files.

### Basic Understanding

The TTFont demo only defines the `TTFont` class, which is used just like the `Image` class in The Game Platform's API.
Just like `Image` it is part of the Graphics Subsystem. You can use the `GAME_NO_GRAPHICS` environment variable
to turn it off.

### Rakefile

The Task Automation System used in this, is a modfied version of the one used in the main The Plaform project. It only
includes the `build` task and the `generate_file` task. The build task is modifed for building a shared object.

### Testing

The Testing Framework in this demo wasn't as complex as the one in the main Game Platform project, so I just simply loaded it
to run all tests before the main program in `Start.rb`. This shows the flexibility of how testing can work on The Game Platform!

### Build

*Just like [The Game Platform](https://github.com/ralph-builds-exe/Game#getting-started) you can build with the rake command:*
```sh
rake
```

### Reference Documentation

+ [Graphics Subsystem](https://github.com/ralph-builds-exe/TTFont/blob/stable/Docs/Graphics-Subsystem.md)

### Screenshot

![Text](https://i.imgur.com/1MiAsAO.png)
