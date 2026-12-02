"""Render the rotating projection of the proof tree used in the HTML guide."""
import argparse
from math import cos, pi, sin
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont


def tree():
    nodes = [(0, -1.75, 0)]
    edges = []
    for i in range(5):
        angle = 2 * pi * i / 5 - 1.6
        nodes.append((1.58 * cos(angle), -.16, 1.58 * sin(angle)))
        edges.append((0, i + 1))
    for parent in range(1, 6):
        angle = 2 * pi * (parent - 1) / 5 - 1.6
        for branch in range(3):
            phase = angle + (branch - 1) * .27
            radius = 2.57 + (branch % 2) * .25
            edges.append((parent, len(nodes)))
            nodes.append((radius * cos(phase), 1.65 + (branch % 2) * .16,
                          radius * sin(phase)))
    return nodes, edges


def frame(yaw, fonts):
    image = Image.new('RGB', (880, 414), '#111f26')
    draw = ImageDraw.Draw(image)
    draw.rounded_rectangle((378, 18, 861, 396), radius=18, fill='#172a34',
                           outline='#40595b', width=1)
    title, copy, label = fonts
    draw.text((30, 42), 'PHYSICS COMMONS  PC-000309', font=label, fill='#8ae6cd')
    draw.text((28, 80), 'One edge.', font=title, fill='#f4efe2')
    draw.text((28, 124), 'Two quantum', font=title, fill='#8ae6cd')
    draw.text((28, 169), 'states.', font=title, fill='#8ae6cd')
    draw.multiline_text((31, 255),
                        'Each edge is one ontic atom.\nIts two endpoints are distinct pure\nstate preparations that both assign\nit positive probability.',
                        font=copy, fill='#b9cdca', spacing=7)
    draw.ellipse((32, 375, 42, 385), fill='#f7bf76')
    draw.text((51, 371), 'A–B  ·  SHARED MASS  1/2', font=label, fill='#f7bf76')

    def projection(point):
        x, y, z = point
        pitch = -.30
        xx, zz = x * cos(yaw) - z * sin(yaw), x * sin(yaw) + z * cos(yaw)
        yy, depth = y * cos(pitch) - zz * sin(pitch), y * sin(pitch) + zz * cos(pitch)
        scale = 8.5 / (8.5 + depth)
        return (620 + xx * 69 * scale, 206 + yy * 69 * scale, depth, scale)

    nodes, edges = tree()
    for radius in (.65, 1.30, 1.95, 2.60):
        ring = [projection((radius * cos(i * pi / 32), 2.08, radius * sin(i * pi / 32)))[:2]
                for i in range(65)]
        draw.line(ring, fill='#2b4148', width=1)
    positions = [projection(p) for p in nodes]
    for i, j in sorted(edges, key=lambda edge: -sum(positions[k][2] for k in edge)):
        if (i, j) != (0, 1):
            draw.line((positions[i][:2], positions[j][:2]), fill='#629388',
                      width=2 if i == 0 else 1)
    draw.line((positions[0][:2], positions[1][:2]), fill='#f7bf76', width=4)
    mx, my = ((positions[0][i] + positions[1][i]) / 2 for i in range(2))
    draw.ellipse((mx-5, my-5, mx+5, my+5), fill='#f7bf76', outline='#111f26')
    for i in sorted(range(len(nodes)), key=lambda k: -positions[k][2]):
        x, y, _, scale = positions[i]
        radius = (8 if i <= 1 else 4.6) * scale
        draw.ellipse((x-radius, y-radius, x+radius, y+radius),
                     fill='#b3f5df' if i <= 1 else '#72b7a9')
        if i <= 1:
            draw.text((x, y-radius-5), 'AB'[i], font=label, fill='#f4efe2', anchor='ms')
    return image


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('output', type=Path)
    parser.add_argument('--serif', default='/System/Library/Fonts/Supplemental/Georgia.ttf')
    parser.add_argument('--sans', default='/System/Library/Fonts/Supplemental/Arial.ttf')
    args = parser.parse_args()
    fonts = (ImageFont.truetype(args.serif, 43), ImageFont.truetype(args.sans, 16),
             ImageFont.truetype(args.sans, 13))
    images = [frame(.34 + n*2*pi/48, fonts) for n in range(48)]
    images[0].save(args.output, save_all=True, append_images=images[1:],
                   duration=90, loop=0, optimize=True, disposal=1)


if __name__ == '__main__':
    main()
