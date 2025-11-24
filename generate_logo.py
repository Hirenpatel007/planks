from PIL import Image, ImageDraw, ImageFont
import os

def create_logo():
    # Create assets directory if it doesn't exist
    if not os.path.exists('assets'):
        os.makedirs('assets')

    # Size of the icon (1024x1024 is good for high res)
    size = (1024, 1024)

    # Colors
    wood_dark = (101, 67, 33)
    wood_light = (181, 101, 29)
    text_color = (255, 255, 255)

    # Create image
    img = Image.new('RGBA', size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Draw rounded rectangle (Wood Plank)
    padding = 50
    rect_coords = [padding, padding, size[0]-padding, size[1]-padding]
    draw.rounded_rectangle(rect_coords, radius=150, fill=wood_dark, outline=wood_light, width=20)

    # Draw inner texture lines (simplified wood grain)
    for i in range(100, 1000, 100):
        draw.line([(padding + 20, i), (size[0] - padding - 20, i)], fill=wood_light, width=5)

    # Draw Text "W"
    # Try to load a default font, otherwise use default
    try:
        # This path is for Windows, might vary
        font = ImageFont.truetype("arial.ttf", 600)
    except IOError:
        font = ImageFont.load_default()

    # Calculate text position to center it
    text = "W"

    # Get bounding box of text
    left, top, right, bottom = draw.textbbox((0, 0), text, font=font)
    text_width = right - left
    text_height = bottom - top

    x = (size[0] - text_width) / 2 - left
    y = (size[1] - text_height) / 2 - top

    draw.text((x, y), text, font=font, fill=text_color)

    # Save
    img.save('assets/icon.png')
    print("Logo saved to assets/icon.png")

if __name__ == "__main__":
    create_logo()
