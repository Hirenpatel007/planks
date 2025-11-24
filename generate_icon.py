from PIL import Image, ImageDraw, ImageFont
import os

def create_logo():
    # Create a 1024x1024 image with a wood-like color background
    width = 1024
    height = 1024
    background_color = (139, 69, 19)  # SaddleBrown

    img = Image.new('RGB', (width, height), color=background_color)
    d = ImageDraw.Draw(img)

    # Draw some darker wood grain lines
    line_color = (101, 67, 33) # Dark Brown
    for i in range(0, height, 100):
        d.line([(0, i), (width, i)], fill=line_color, width=5)
        d.line([(0, i+50), (width, i+50)], fill=line_color, width=2)

    # Draw a "Plank" shape in the center
    plank_color = (205, 133, 63) # Peru
    rect_margin = 150
    d.rectangle([rect_margin, rect_margin, width-rect_margin, height-rect_margin], fill=plank_color, outline=(60, 30, 0), width=20)

    # Add Text "WP" or "Planks"
    # Since we might not have a specific font, we'll draw simple shapes or try default font
    # Drawing a simple "P" shape

    # Draw a calculator icon or symbol inside
    # White screen area
    screen_margin = 300
    d.rectangle([screen_margin, 300, width-screen_margin, 500], fill=(240, 248, 255))

    # Buttons
    btn_start_y = 550
    btn_size = 100
    gap = 50
    cols = 3

    start_x = (width - (cols * btn_size + (cols-1) * gap)) // 2

    for r in range(2):
        for c in range(3):
            x = start_x + c * (btn_size + gap)
            y = btn_start_y + r * (btn_size + gap)
            d.rectangle([x, y, x+btn_size, y+btn_size], fill=(60, 60, 60))

    # Save the image
    output_path = os.path.join('assets', 'icon.png')
    img.save(output_path)
    print(f"Logo created at {output_path}")

if __name__ == "__main__":
    create_logo()
