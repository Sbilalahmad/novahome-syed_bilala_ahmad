"""Build the D31 NovaHome manual PDFs.

Writes one HTML source and one PDF per manual into this folder:
  NovaFrost_Fridge_User_Manual   - error-code table (table test)
  NovaWash_Washer_User_Manual    - Quick Care Card picture whose text exists only inside the image (image test)
  NovaBake_Oven_User_Manual
  NovaClean_Vacuum_User_Manual
The fifth manual, NovaCool_AC_User_Manual.pdf, is reused from D26.

Run: python3 data360/unstructured/d31_build_manuals.py
Needs Pillow and google-chrome (headless print to PDF).
"""
import pathlib
import subprocess

from PIL import Image, ImageDraw, ImageFont

HERE = pathlib.Path(__file__).resolve().parent
FONT = "/usr/share/fonts/google-noto/NotoSans-Regular.ttf"
FONT_BOLD = "/usr/share/fonts/google-noto/NotoSans-Bold.ttf"

STYLE = """@page{size:A4;margin:20mm}body{font:11pt/1.5 Arial,sans-serif;color:#222}
h1{font-size:24pt;margin:0 0 4pt}h2{font-size:15pt;margin:20pt 0 6pt;break-after:avoid}h3{font-size:12pt;margin:12pt 0 4pt;break-after:avoid}
table{border-collapse:collapse;width:100%;margin:8pt 0}th,td{border:1px solid #999;padding:5pt;text-align:left;vertical-align:top}th{background:#e8eef0}td:first-child{white-space:nowrap}tr{break-inside:avoid}
figure{margin:10pt 0;break-inside:avoid}img{width:100%;box-sizing:border-box;border:1px solid #999}"""


def page(title, body):
    return (f'<!DOCTYPE html>\n<html lang="en"><head><meta charset="utf-8"><title>{title}</title>\n'
            f"<style>\n{STYLE}\n</style></head><body>\n{body}\n</body></html>\n")


def quick_care_card():
    """Washer Quick Care Card. These three facts appear only in this picture, never in the manual text."""
    w, h = 1400, 600
    img = Image.new("RGB", (w, h), "white")
    d = ImageDraw.Draw(img)
    f_title = ImageFont.truetype(FONT_BOLD, 48)
    f_head = ImageFont.truetype(FONT_BOLD, 36)
    f_text = ImageFont.truetype(FONT, 32)
    d.rectangle([0, 0, w, 100], fill="#1f4e79")
    d.text((40, 22), "NovaWash NW-800  Quick Care Card", font=f_title, fill="white")
    boxes = [
        ("Child Lock", ["Hold TEMP and SPIN", "together for 3 seconds.", "A key symbol lights up.", "Repeat to unlock."]),
        ("Drum Clean", ["Run program 12 at 90 °C", "every 40 washes,", "with the drum empty.", "Takes 1 h 50 min."]),
        ("Wool", ["Program 7. Maximum", "30 °C and 800 rpm.", "Load at most 2 kg.", "Use wool detergent."]),
    ]
    bw, gap, top = 420, 30, 140
    for i, (head, lines) in enumerate(boxes):
        x = 40 + i * (bw + gap)
        d.rounded_rectangle([x, top, x + bw, h - 40], radius=24, outline="#1f4e79", width=5, fill="#f2f6fa")
        d.text((x + 30, top + 30), head, font=f_head, fill="#1f4e79")
        for j, line in enumerate(lines):
            d.text((x + 30, top + 110 + j * 52), line, font=f_text, fill="#222")
    img.save(HERE / "NovaWash_Quick_Care_Card.png")


FRIDGE = """<h1>NovaFrost Fridge User Manual</h1>
<p>NovaHome bottom-freezer refrigerator, model NF-450. Manual version 1.0. NovaHome is a fictional company used for training.</p>

<h2>1. Safety</h2>
<p>Connect the refrigerator to an earthed 230 V socket. Do not use an extension cord. Keep the ventilation openings at the back free, and leave 5 cm of space between the back of the cabinet and the wall.</p>
<p>The refrigerator uses R-600a refrigerant, which is flammable. Do not damage the refrigerant pipes at the back. Do not use electrical devices such as ice cream makers inside the food compartments.</p>

<h2>2. Installation</h2>
<p>Keep the refrigerator upright during transport. If it was laid on its side, wait 4 hours before you switch it on, so that the oil can flow back into the compressor. Place it on a level floor away from ovens, radiators and direct sunlight.</p>
<p>The first time you switch it on, the fridge needs about 6 hours to reach its set temperature. Do not put food inside until then.</p>

<h2>3. Temperature settings</h2>
<p>Press FRIDGE or FREEZER on the control panel to choose a compartment, then press + or - to change the temperature. The recommended setting is 3 °C for the fridge and -18 °C for the freezer. The fridge range is 1 to 8 °C, and the freezer range is -15 to -24 °C.</p>
<p>Press SUPER FREEZE before you add a large amount of fresh food. The freezer then runs at -24 °C for 26 hours and returns to its normal setting by itself.</p>
<p>Vacation mode holds the fridge at 15 °C to save energy while you are away. Remove all food from the fridge before you use it. The freezer keeps its normal setting.</p>

<h2>4. Water dispenser and ice maker</h2>
<p>The water dispenser and ice maker need a cold-water connection with a pressure of 1.5 to 8 bar. After installation, dispense and throw away the first 3 liters of water to flush the system.</p>
<p>Replace the water filter every 6 months, or sooner if the water flow becomes slow. The replacement part number is NF-W450. Turn the old filter a quarter turn to the left to remove it.</p>

<h2>5. Cleaning</h2>
<p>Switch the refrigerator off before you clean it. Wash the shelves and drawers in lukewarm water with mild soap. Do not wash glass shelves in the dishwasher. Clean the door seals with clean water and dry them well.</p>
<p>Vacuum the condenser coils at the bottom of the cabinet twice a year. Dust on the coils makes the compressor work harder and raises energy use.</p>

<h2>6. Error codes</h2>
<p>An error code appears on the display when the refrigerator finds a problem. Look up the code in the table below.</p>
<table><tr><th>Code</th><th>Meaning</th><th>What to do</th></tr>
<tr><td>RF-07</td><td>Freezer fan fault. The fridge cools weakly.</td><td>Check that no food blocks the air vent at the back of the freezer. If RF-07 returns, book a repair.</td></tr>
<tr><td>RF-12</td><td>A door has been open for more than 5 minutes.</td><td>Close the door firmly. Check that no shelf or food stops it from closing.</td></tr>
<tr><td>RF-21</td><td>The power was cut for more than 2 hours.</td><td>Check the food in both compartments and throw away anything that has thawed. Press ALARM for 3 seconds to clear the code.</td></tr>
<tr><td>RF-30</td><td>The ice maker gets no water.</td><td>Open the water tap behind the refrigerator and check that the hose is not bent.</td></tr>
<tr><td>RF-44</td><td>Defrost heater fault. Ice builds up in the freezer.</td><td>Unplug the refrigerator for 30 minutes. If RF-44 returns, book a repair.</td></tr></table>

<h2>7. Warranty</h2>
<p>The standard warranty covers parts and labor for 2 years from the purchase date. The sealed cooling system, which includes the compressor, is covered for 10 years.</p>
<p>The warranty does not cover glass shelves, light bulbs, water filters or damage from a missing water filter. To make a claim, contact NovaHome Support with the serial number and proof of purchase. The serial number is on a label inside the fridge, on the left wall.</p>"""

WASHER = """<h1>NovaWash Washer User Manual</h1>
<p>NovaHome front-loading washing machine, model NW-800. Manual version 1.0. NovaHome is a fictional company used for training.</p>

<h2>1. Safety</h2>
<p>Remove the four transport bolts from the back of the machine before the first wash. If you do not remove them, the machine shakes strongly and can be damaged. Keep the bolts, because you need them if you move the machine.</p>
<p>Do not open the door while the drum contains water. The door stays locked for 2 minutes after a program ends.</p>

<h2>2. Installation</h2>
<p>Place the machine on a firm, level floor. Turn the feet to level it, then tighten the lock nuts. Connect the inlet hose to a cold-water tap with a pressure of 1 to 10 bar. Hang the drain hose at a height between 60 and 100 cm.</p>

<h2>3. Loading and detergent</h2>
<p>The maximum load is 8 kg of dry cotton. Do not press the laundry down. Empty all pockets and close zips before you wash.</p>
<p>The detergent drawer has three compartments. Compartment I is for prewash detergent, compartment II is for main wash detergent and the flower compartment is for fabric softener. Do not fill fabric softener above the MAX line.</p>

<h2>4. Programs</h2>
<p>Turn the program dial to choose a program. The Cotton program washes at up to 90 °C and spins at up to 1400 rpm. The Synthetics program washes at up to 60 °C and spins at up to 1000 rpm. Quick 15 washes a load of at most 2 kg in 15 minutes at 30 °C.</p>
<p>The Quick Care Card below shows three settings you need less often. Keep it near the machine.</p>
<figure><img alt="" src="NovaWash_Quick_Care_Card.png"></figure>

<h2>5. Cleaning and maintenance</h2>
<p>Clean the drain pump filter once a month. Open the small flap at the bottom right of the machine, put a shallow tray under it and turn the filter to the left. Remove lint and coins, then screw the filter back in firmly.</p>
<p>Wipe the door seal after each wash and leave the door open a little, so the drum can dry. Clean the detergent drawer every two months under warm running water.</p>

<h2>6. Error codes</h2>
<p>Error code WE-01 means the machine gets no water. Open the tap fully and check that the inlet hose is not bent. Error code WE-03 means the water does not drain. Clean the drain pump filter and check the drain hose. Error code WE-05 means the door is not closed. Close the door until it clicks. Error code WE-09 means the load is unbalanced. Spread the laundry evenly and restart the spin.</p>

<h2>7. Warranty</h2>
<p>The standard warranty covers parts and labor for 2 years from the purchase date. The inverter motor is covered for 10 years. The warranty does not cover damage caused by transport bolts that were not removed, or by foreign objects such as coins in the pump.</p>"""

OVEN = """<h1>NovaBake Oven User Manual</h1>
<p>NovaHome built-in electric oven, model NB-60. Manual version 1.0. NovaHome is a fictional company used for training.</p>

<h2>1. Safety</h2>
<p>A qualified electrician must connect the oven to a dedicated 20 A circuit. The oven door gets hot during use, so keep children away. Do not store flammable items inside the oven or in the drawer below it.</p>
<p>Never line the bottom of the oven with aluminium foil. Foil traps heat and can damage the enamel, and this damage is not covered by the warranty.</p>

<h2>2. Before first use</h2>
<p>Remove all packaging and protective film. Heat the empty oven at 250 °C for 1 hour with a window open to burn off manufacturing oils. A slight smell during this first heating is normal.</p>

<h2>3. Cooking functions</h2>
<p>Turn the function knob to choose a cooking function, then turn the temperature knob. The oven range is 50 to 275 °C. Conventional heat uses the top and bottom elements and suits cakes and bread. Fan bake spreads heat evenly, so set it 20 °C lower than a conventional recipe. Grill uses only the top element and works with the door closed.</p>
<p>The oven reaches 200 °C in about 8 minutes. The preheat light turns off when the set temperature is reached.</p>
<p>To lock the controls, hold the CLOCK and - buttons together for 5 seconds. Repeat to unlock.</p>

<h2>4. Self-cleaning</h2>
<p>The pyrolytic cleaning program heats the oven to 480 °C and turns food residue into ash. It takes 2 hours. The door locks automatically during the program and stays locked until the oven cools below 250 °C.</p>
<p>Remove the shelves, trays and shelf runners before you start self-cleaning. After the program, wipe away the ash with a damp cloth when the oven is cold.</p>

<h2>5. Replacing the oven light</h2>
<p>The oven light uses a 25 W G9 halogen bulb rated for 300 °C. Switch the oven off at the wall and let it cool. Turn the glass cover to the left, replace the bulb without touching the glass with bare fingers and refit the cover.</p>

<h2>6. Error codes</h2>
<p>Error code F3 means the door lock failed during self-cleaning. Switch the oven off at the wall for 1 minute and try again. If F3 returns, book a repair. Error code F9 means the temperature sensor is faulty. Do not use the oven, and book a repair.</p>

<h2>7. Warranty</h2>
<p>The standard warranty covers parts and labor for 2 years from the purchase date. Light bulbs, shelves and damage to the enamel from foil or cleaning sprays are not covered. Register the oven in the NovaHome app within 60 days of purchase to extend the warranty by 1 year.</p>"""

VACUUM = """<h1>NovaClean Vacuum User Manual</h1>
<p>NovaHome cordless stick vacuum cleaner, model NV-20. Manual version 1.0. NovaHome is a fictional company used for training.</p>

<h2>1. Safety</h2>
<p>Use only the NovaHome charger supplied with the vacuum. Do not vacuum water, ash, glass or burning cigarettes. Do not charge the battery below 5 °C or above 40 °C.</p>

<h2>2. Charging</h2>
<p>A full charge takes 4.5 hours. The battery lights show the charge level: three white lights mean more than 70%, and one white light means less than 30%. Fully charge the battery before the first use.</p>

<h2>3. Power modes and run time</h2>
<p>Press the mode button to switch between Eco, Auto and Boost. A full battery runs for up to 45 minutes in Eco mode, 25 minutes in Auto mode and 12 minutes in Boost mode. Run time is shorter with the motorized floor head.</p>
<p>In Auto mode, a dust sensor raises the suction when it finds fine dust and lowers it on clean floors.</p>

<h2>4. Emptying the bin</h2>
<p>Empty the dust bin when the dirt reaches the MAX line. Hold the vacuum over a waste bin and push the red lever down. The bin opens at the bottom.</p>

<h2>5. Filters</h2>
<p>Wash the HEPA filter in cold water once a month. Do not use soap. Let it dry for 24 hours before you refit it, because a damp filter damages the motor.</p>
<p>Replace the HEPA filter every 9 months. The replacement part number is NV-H20.</p>

<h2>6. Troubleshooting</h2>
<p>If the red light blinks 3 times and the vacuum stops, there is a blockage. Switch it off and check the bin, the wand and the floor head for blocked items. If the red light stays on, the battery is too hot or too cold. Let it reach room temperature and try again.</p>
<p>If the brush bar does not turn, hair may be wound around it. Press the release button on the floor head, pull out the brush bar and cut the hair away.</p>

<h2>7. Warranty</h2>
<p>The motor is covered for 3 years from the purchase date. The battery is covered for 1 year. Filters, brush bars and damage from vacuuming liquids are not covered.</p>"""


def build(name, title, body):
    html_path = HERE / f"{name}.html"
    pdf_path = HERE / f"{name}.pdf"
    html_path.write_text(page(title, body), encoding="utf-8")
    subprocess.run(["google-chrome", "--headless=new", "--disable-gpu", "--no-pdf-header-footer",
                    f"--print-to-pdf={pdf_path}", html_path.as_uri()],
                   check=True, capture_output=True, timeout=120)
    print("wrote", pdf_path.name)


if __name__ == "__main__":
    quick_care_card()
    build("NovaFrost_Fridge_User_Manual", "NovaFrost Fridge User Manual", FRIDGE)
    build("NovaWash_Washer_User_Manual", "NovaWash Washer User Manual", WASHER)
    build("NovaBake_Oven_User_Manual", "NovaBake Oven User Manual", OVEN)
    build("NovaClean_Vacuum_User_Manual", "NovaClean Vacuum User Manual", VACUUM)
