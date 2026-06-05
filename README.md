# Numworks Bad Apple.

A small demo for numworks calculators which runs Bad Apple!!.

## Building and running
[I recommend reading my more general overview of this template](template README.md)
- `make run` compiles and runs the program on the simulator
- `make PLATFORM=device run` does the same but uploads it to a calculator

## How is the video encoded
The rle files store the video as one long scanline, the decoder is expected to know the dimensions of the video and the framerate.

The rle files are a sequence of bytes which work like this:
- the first bit of the byte defines whether the pixel is black (0) or white (1)
- The subsequent 7 bits define how long that specific colour goes on for

### What are the properties of the rle files contained in the src folder?
- bad_apple.rle: 160x120px at 10fps (the smallest full video file)
- bad_apple\_cut.rle: 160x120px at 10fps (cut to only the first 100 frames)
- bad_apple\_smaller.rle 106x80px at 30fps
- bad_apple\_big.rle 320x240px at 15fps

### How do I change the video?
The encoder script just has to be run to encode the video, any preferences must be done by changing the code itself
- The resolution and framerate are defined right at the top of the script
- The video input and output locations are defined at the end

The C program defines several macros at the top, that's all you have to change
- `FRAME_INTERVAL` : Interval in ms between frames
- `PIXEL_WIDTH` and `PIXEL_HEIGHT` : How much each pixel is scaled, for shrunken videos.
- `WIDTH` and `HEIGHT` : The dimensions of the video.

# Credits
- Template by Jkozaka, derived from sample C program by [Numworks](https://github.com/numworks/epsilon).
- The encoder script was made by ChatGPT because I couldn't be bothered to learn openCV, apparently it's much simpler than I expected but it is what it is.
- Bad apple!! originally by ZUN, remixed by Alstroemeria Records.
- Video by Anira, with characters created by ZUN.