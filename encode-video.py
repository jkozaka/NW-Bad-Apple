import cv2

# Quick vibecoded script by chatgpt bcs I'll admit I couldn't be bothered to learn opencv, it seems mad easy tho so we'll soon see.

frameskip = 2
resized_width	=	320
resized_height = 240

def encode_row(row):
    """
    Encode a single monochrome row.

    Byte format:
        bit 7      = colour (1 = white, 0 = black)
        bits 0-6   = run length (1-127)
    """

    encoded = bytearray()

    current_colour = int(row[0])
    run_length = 1

    for pixel in row[1:]:

        pixel = int(pixel)

        if pixel == current_colour and run_length < 127:
            run_length += 1

        else:
            encoded.append(
                (current_colour << 7) | run_length
            )

            current_colour = pixel
            run_length = 1

    encoded.append(
        (current_colour << 7) | run_length
    )

    return encoded


def process_video(video_path, output_file):

    cap = cv2.VideoCapture(video_path)

    frame_count = 0

    with open(output_file, "wb") as outfile:

        while True:
						
						if frame_count % 100 == 0:
                print(f"Encoded {frame_count} frames")
						
            success, frame = cap.read()

            if frame_count % frameskip != 0:
                frame_count += 1
                continue

            if not success:
                break

            # Convert to grayscale
            gray = cv2.cvtColor(
                frame,
                cv2.COLOR_BGR2GRAY
            )

            # Resize to 320x240
            gray = cv2.resize(
                gray,
                (resized_width, resized_height)
            )

            # Convert to monochrome
            _, binary = cv2.threshold(
                gray,
                0,
                255,
                cv2.THRESH_BINARY | cv2.THRESH_OTSU
            )

            binary = (binary > 0).astype("uint8")

            # Encode all rows directly into output file
            for row in binary:
                outfile.write(
                    encode_row(row)
                )

            frame_count += 1

    cap.release()

    print(f"Finished. Total frames: {frame_count}")


if __name__ == "__main__":

    process_video(
        "src/bad_apple.mp4",		# Input file
        "src/bad_apple_big.rle"	#	Output file
    )
