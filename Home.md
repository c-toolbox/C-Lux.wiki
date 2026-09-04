# Patterns

Every look in C-Lux is built by stacking pattern layers. A pattern is a small animation that paints the whole ring on every tick, together with an alpha channel that says how strongly it covers the layers beneath it. The server blends the stack from the bottom up into a single frame and pushes that frame out over Art-Net, so a finished look is usually two or three patterns on top of each other rather than one clever effect: a gradient wash for the base tone, a comet or a ripple for movement, and a sparkle on top for texture.

This page lists every pattern that ships with C-Lux, in the order they appear in the editor's _Add pattern_ menu. In addition to the options documented below, every pattern has three shared controls: a **Name**, a unique label used to identify it in the API and in saved scenes; an **Enabled** toggle, which leaves the layer in the list but skips it while blending; and **Opacity**, which scales how strongly the layer covers the ones beneath it, so any pattern can be dropped back to a hint of itself over a base wash. Positions, widths and speeds are expressed as fractions of the ring rather than in light counts, so a pattern keeps its look if the installation is later rebuilt with a different number of LEDs.

## Contents

- [Static](#static)
- [Moving Gaussian](#moving-gaussian)
- [Sparkle](#sparkle)
- [Rainbow](#rainbow)
- [Sine Wave](#sine-wave)
- [Comet](#comet)
- [Bounce](#bounce)
- [Pulse](#pulse)
- [Gradient](#gradient)
- [Color Cycle](#color-cycle)
- [Fire](#fire)
- [Theater Chase](#theater-chase)
- [Aurora](#aurora)
- [Ripple](#ripple)
- [Audio](#audio)
- [Video](#video)

---

## Static

Static is the simplest pattern there is: it fills the ring with one color and leaves it there. Nothing animates, nothing decays, and the layer costs almost nothing to render. It exists to be the floor of a stack — the base wash that everything else sits on — and it is also what the operator-facing work-light control drives behind the scenes, where the server fades it from one color to the next instead of snapping.

What makes it more than a flat fill is the range. By setting a start and an end position you can restrict the lit arc to any section of the ring, which is how you light one side of a dome, mark the entrance, or fence off a segment that another pattern should not have to fight with. Lights outside the range are left fully transparent rather than painted black, so a Static layer with a narrow range can sit on top of an animated one without punching a hole in it. If the end position precedes the start the arc simply wraps around the seam, and if the two are equal the whole ring is lit.

**Configuration**

| Option                 | Default        | Description                                                                                       |
| ---------------------- | -------------- | ------------------------------------------------------------------------------------------------- |
| Color                  | `77, 171, 247` | The color every light in the range is set to.                                                     |
| Range start (fraction) | `0`            | Where the lit arc begins, as a share of the ring (0–1).                                           |
| Range end (fraction)   | `1`            | Where the lit arc ends. Wraps the seam when it precedes the start; equal values light everything. |

![Static preview](patterns/static.webp)

---

## Moving Gaussian

Moving Gaussian is a single soft blob of light that travels around the ring. Its brightness falls off as a Gaussian curve either side of the centre, which means it has no hard edge at all: the bump fades smoothly into the background and the eye reads it as a glow drifting past rather than a lit segment being switched on and off. It is the pattern to reach for when you want motion that feels physical and calm.

The width of the glow is set by sigma, the standard deviation of the curve expressed as a fraction of the ring, so a small sigma gives a tight spot and a large one gives a wide, barely-there swell that may cover most of the circumference. Speed is measured in full turns per second and may be negative to reverse the direction of travel; the pattern accumulates sub-light movement between ticks, so even very slow speeds keep creeping forward instead of stalling. The origin sets where the blob starts, which matters when you run two of these layers together and want them to chase each other at a fixed offset.

**Configuration**

| Option            | Default        | Description                                                 |
| ----------------- | -------------- | ----------------------------------------------------------- |
| Color             | `77, 171, 247` | The color of the glow.                                      |
| Sigma (fraction)  | `0.04`         | Width of the Gaussian falloff as a share of the ring (0–1). |
| Speed (turns/s)   | `0.07`         | Full turns around the ring per second; negative reverses.   |
| Origin (fraction) | `0`            | Starting position of the blob as a share of the ring (0–1). |

![Moving Gaussian preview](patterns/moving-gaussian.webp)

---

## Sparkle

Sparkle lights individual LEDs at random and lets each one fade back out on its own. Every sparkle ignites at full brightness and then decays exponentially, so at any moment the ring shows a scatter of points at every stage of fading. It is a texture layer rather than a look in its own right: laid over a gradient or an aurora it reads as glitter, frost or drifting stars, and over black it becomes a sparse starfield.

Density controls how many sparkles are lit per second, measured as a share of the ring — a value of `1` ignites as many sparkles per second as there are lights, so useful settings are usually well under that. Decay controls how long each one lingers: a high decay gives a hard, camera-flash twinkle, while a low decay leaves the sparkles glowing long enough to overlap and build a shimmer. The two interact, so raising the density while lowering the decay is the quickest way to go from occasional flecks to a continuous field of light.

**Configuration**

| Option           | Default         | Description                                                                |
| ---------------- | --------------- | -------------------------------------------------------------------------- |
| Color            | `255, 255, 255` | The color each sparkle ignites at.                                         |
| Density (ring/s) | `0.14`          | Share of the ring igniting per second; `1` means one per light per second. |
| Decay            | `3`             | Exponential fade rate; higher fades sparkles out faster.                   |

![Sparkle preview](patterns/sparkle.webp)

---

## Rainbow

Rainbow spreads the full hue circle around the ring and scrolls it. Because the hue is derived from each light's position rather than from a pair of chosen colors, the layer is always fully saturated across the whole spectrum and always fully opaque — it covers whatever is underneath it. It is the classic demo look, and it is also genuinely useful as a quick check that every light in a newly installed strip is addressed and mapped in the right order.

Cycles decides how many complete rainbows are laid around the circumference: one gives a single continuous spectrum that meets itself at the seam, while higher values give repeating bands that read more like a spinning color wheel. Speed is the scroll rate in degrees of hue per second and may be negative to reverse it; setting it to zero freezes the spectrum in place. Saturation and value are the usual HSV controls, and pulling both down turns the pattern from a hard rainbow into a soft pastel wash that sits much more comfortably under other layers.

**Configuration**

| Option      | Default | Description                                                      |
| ----------- | ------- | ---------------------------------------------------------------- |
| Speed (°/s) | `60`    | Hue scroll rate in degrees per second; negative reverses.        |
| Cycles      | `1`     | Number of complete rainbows laid around the ring.                |
| Saturation  | `1`     | HSV saturation (0–1); lower values wash the colors toward white. |
| Value       | `1`     | HSV brightness (0–1).                                            |

![Rainbow preview](patterns/rainbow.webp)

---

## Sine Wave

Sine Wave modulates the brightness of a single color with a travelling sine, producing evenly spaced bright crests separated by dim troughs that slide around the ring. Unlike Moving Gaussian it is periodic: the whole circumference is covered by repeating swells rather than by one isolated bump, which makes it the natural choice for a continuous, breathing background that never quite holds still.

Wavelength is given as a fraction of the ring, so `0.14` fits about seven crests around it and larger values give fewer, broader swells. Speed is again in turns per second and takes negative values to reverse the direction of travel. Min and max set the range the brightness oscillates between, and they are what turn the pattern from a strobing effect into a subtle one: raising the minimum keeps the troughs lit so the ring never goes dark, while lowering the maximum flattens the crests. Setting min equal to max produces a flat, uniform fill.

**Configuration**

| Option                | Default        | Description                                               |
| --------------------- | -------------- | --------------------------------------------------------- |
| Color                 | `77, 171, 247` | The color being modulated.                                |
| Wavelength (fraction) | `0.14`         | Distance between crests as a share of the ring (>0 to 1). |
| Speed (turns/s)       | `0.07`         | Travel rate in full turns per second; negative reverses.  |
| Min                   | `0`            | Brightness at the trough of the wave (0–1).               |
| Max                   | `1`            | Brightness at the crest of the wave (0–1).                |

![Sine Wave preview](patterns/sine-wave.webp)

---

## Comet

Comet sends a bright head around the ring trailing an exponentially fading tail behind it. The tail is drawn behind the head in the direction of travel, so the effect has a clear sense of motion and direction that a symmetric bump like Moving Gaussian does not. It is the workhorse pattern for anything that needs to feel like it is going somewhere: a sweep at the start of a show, a pointer running toward an exit, or a chase that circles the dome continuously.

The tail length is a fraction of the ring and controls how far the fade reaches behind the head; short tails read as a bullet, long ones as a smear of light. Direction flips the travel between forward and backward around the strip. The start and end positions are the interesting part: leave them equal and the comet loops the full ring with its tail trailing across the seam, or set them apart and the comet runs only that arc, restarting at the start position once the head reaches the end. That makes it easy to confine the movement to one visible section of the installation.

**Configuration**

| Option           | Default         | Description                                                       |
| ---------------- | --------------- | ----------------------------------------------------------------- |
| Color            | `255, 255, 255` | The color of the head and tail.                                   |
| Speed (turns/s)  | `0.1`           | Travel rate in full turns per second.                             |
| Tail (fraction)  | `0.06`          | Length of the fading trail as a share of the ring (0–1).          |
| Direction        | `Forward`       | Travel direction around the strip: forward or backward.           |
| Start (fraction) | `0`             | Where the head starts each pass (0–1).                            |
| End (fraction)   | `0`             | Where the pass ends. The same start and end loops the whole ring. |

![Comet preview](patterns/comet.webp)

---

## Bounce

Bounce takes the same soft Gaussian blob as Moving Gaussian but reverses it at the ends instead of letting it run in circles. The bump travels one full turn, turns around at the seam, and comes back the other way, giving a slow ping-pong motion. Because the direction change happens at the point where the strip closes on itself, the reversal reads as a deliberate turn rather than as the pattern hitting an invisible wall.

Sigma sets the width of the blob exactly as it does for Moving Gaussian, as a fraction of the ring, and the falloff wraps around the seam so the glow is never clipped. Speed is in turns per second and governs how long each traverse takes; negative values simply start the bump off in the other direction. Two Bounce layers in complementary colors running at slightly different speeds drift in and out of phase with each other and make a good, low-effort ambient look.

**Configuration**

| Option           | Default        | Description                                                 |
| ---------------- | -------------- | ----------------------------------------------------------- |
| Color            | `77, 171, 247` | The color of the bouncing glow.                             |
| Sigma (fraction) | `0.04`         | Width of the Gaussian falloff as a share of the ring (0–1). |
| Speed (turns/s)  | `0.1`          | Travel rate in full turns per second before it reverses.    |

![Bounce preview](patterns/bounce.webp)

---

## Pulse

Pulse holds one color across the whole ring and breathes its brightness up and down on a cosine curve. There is no spatial component at all — every light is always the same — so it is purely a change over time, and that is what makes it so easy to combine with other layers. Underneath a comet or a sparkle it turns a static base wash into something that feels alive without competing for attention.

The period is the time in seconds for one complete breath, from dark through bright and back, so larger values give the slow swell you want for ambient use and small ones give an urgent throb. Min and max bound the brightness the pulse travels between: leaving the minimum above zero keeps the ring lit at all times and gives a gentle shimmer, while a minimum of zero takes the layer fully transparent at the bottom of each cycle and lets whatever is beneath it show through.

**Configuration**

| Option     | Default        | Description                                                    |
| ---------- | -------------- | -------------------------------------------------------------- |
| Color      | `77, 171, 247` | The color being pulsed.                                        |
| Period (s) | `3`            | Seconds for one full brightness cycle; must be greater than 0. |
| Min        | `0`            | Brightness at the bottom of the cycle (0–1).                   |
| Max        | `1`            | Brightness at the top of the cycle (0–1).                      |

![Pulse preview](patterns/pulse.webp)

---

## Gradient

Gradient blends two colors around the ring using a cosine interpolation, so the two ends meet at the seam without a visible join. The result is a smooth two-tone wash where each color dominates one half of the circumference and the mixture between them shifts continuously. It is the most useful base layer in the system: opaque, quiet, and immediately more interesting than a flat fill.

The drift rate slides the whole gradient around the ring, measured in complete cycles per second, and is deliberately small by default — a tenth of a cycle per second takes ten seconds to come back around, which is slow enough that an audience registers the color changing without noticing the movement. Negative values drift the other way and zero holds the gradient still, which is what you want if you are using it to give one side of a dome a different tone from the other.

**Configuration**

| Option           | Default        | Description                                                      |
| ---------------- | -------------- | ---------------------------------------------------------------- |
| Color A          | `77, 171, 247` | The first of the two blended colors.                             |
| Color B          | `247, 77, 77`  | The second of the two blended colors.                            |
| Drift (cycles/s) | `0.1`          | How fast the gradient slides around the ring; negative reverses. |

![Gradient preview](patterns/gradient.webp)

---

## Color Cycle

Color Cycle sets every light on the ring to the same color and walks that color around the hue circle. Where Rainbow spreads the spectrum across space, this pattern spreads it across time: the whole installation is one color at any instant, and that color slowly becomes the next. It is an opaque, full-coverage layer, which makes it a good base for long ambient periods when you want the room to change mood without anything visibly moving.

Speed is the hue rate in degrees per second, so the default of `30` completes the full circle in twelve seconds and small values stretch that out to minutes. Saturation and value are the standard HSV controls: dropping the saturation gives pastel tints instead of primaries, and dropping the value dims the whole cycle. A low speed with a reduced saturation is a common house-light setting, subtle enough that visitors only notice the color has changed when they look back.

**Configuration**

| Option      | Default | Description                                                    |
| ----------- | ------- | -------------------------------------------------------------- |
| Speed (°/s) | `30`    | Hue rate in degrees per second; negative cycles the other way. |
| Saturation  | `1`     | HSV saturation (0–1); lower values give pastel tints.          |
| Value       | `1`     | HSV brightness (0–1).                                          |

![Color Cycle preview](patterns/color-cycle.webp)

---

## Fire

Fire runs the classic Fire2012 heat simulation around the ring. Each cell of a heat array is cooled by a random amount every step, the remaining heat drifts upward and diffuses into its neighbours, and new sparks ignite at random near the base. The heat values are then mapped onto a black-red-orange-yellow-white ramp, which is why the flames look like flames rather than like a color animation: the brightest cells genuinely are the hottest ones.

Only half the ring is simulated and the result is mirrored, so the flame base sits at the front of the installation and the fire licks away in both directions symmetrically. The simulation runs on a fixed 30 Hz step regardless of the configured tick rate, so the look is identical on any installation. Cooling sets how aggressively heat is lost — raise it for short, choppy flames and lower it for tall, lazy ones — while sparking is the probability of a new ember appearing on each step, which controls how busy and how continuously fed the fire is.

**Configuration**

| Option   | Default | Description                                                             |
| -------- | ------- | ----------------------------------------------------------------------- |
| Cooling  | `55`    | How fast heat is lost each step; higher gives shorter, choppier flames. |
| Sparking | `0.6`   | Probability (0–1) of a new ember igniting each step; higher is busier.  |

![Fire preview](patterns/fire.webp)

---

## Theater Chase

Theater Chase lights every _n_-th LED and steps the whole set of lit dots around the ring, the marquee effect from a theatre sign. It is the sharpest pattern in the collection: no falloff, no blending, just hard on-off dots, which is exactly what gives it its mechanical character. Against a dark base it reads as a running chase, and over a colored wash the dots punch through as highlights.

Spacing is the distance between lit dots as a fraction of the ring, rounded to a whole number of lights, so small values give a dense dotted line and larger ones a sparse scatter of individual points. Speed is in turns per second and may be negative to run the chase the other way; the pattern only redraws when the offset actually advances by a whole light, so at low speeds it steps visibly rather than smearing. Note that unlit positions are transparent, not black — the layer never blocks what is beneath it.

**Configuration**

| Option             | Default         | Description                                             |
| ------------------ | --------------- | ------------------------------------------------------- |
| Color              | `255, 255, 255` | The color of the lit dots.                              |
| Spacing (fraction) | `0.02`          | Gap between lit dots as a share of the ring (>0 to 1).  |
| Speed (turns/s)    | `0.05`          | Chase rate in full turns per second; negative reverses. |

![Theater Chase preview](patterns/theater-chase.webp)

---

## Aurora

Aurora sums three sine fields drifting at different, deliberately incommensurable rates to produce soft curtains of light that never repeat exactly. A second, slower and wider field shifts the hue independently of the brightness, so the color and the shape of the curtains move out of step with one another — the detail that keeps the pattern from looking like a sine wave with a color ramp. Brightness is squared before it is applied, which sharpens the bright bands and pushes the gaps between them down toward black.

All the wavenumbers are whole turns of the ring, so the field is continuous across the seam and there is no visible join. Curtains sets how many bands are laid around the circumference and drift sets how fast they migrate, in turns per second; both are best kept low, since the pattern earns its name from being slow. Intensity scales the overall alpha of the layer, which is the control to reach for when the aurora should sit underneath something else rather than dominate the stack.

**Configuration**

| Option          | Default        | Description                                                       |
| --------------- | -------------- | ----------------------------------------------------------------- |
| Color A         | `43, 212, 125` | The color at one end of the hue mix.                              |
| Color B         | `112, 72, 232` | The color at the other end of the hue mix.                        |
| Drift (turns/s) | `0.05`         | How fast the curtains migrate around the ring; negative reverses. |
| Curtains        | `2`            | Number of bands around the ring; rounded to whole turns.          |
| Intensity       | `1`            | Overall opacity of the layer (0–1).                               |

![Aurora preview](patterns/aurora.webp)

---

## Ripple

Ripple drops a wave front at a fixed point on the ring and lets it travel outward in both directions at once, like a stone hitting water. Each front is a Gaussian ring of light that fades as it expands, and a new one is dropped at a regular interval, so several fronts of different ages are usually in flight together. Where two fronts overlap their brightness adds up, which produces the interference highlights that make the pattern read as water rather than as a pair of comets.

A front is retired once it has faded below a visible threshold or its two halves have met on the far side of the ring, so nothing accumulates indefinitely. Speed sets how fast the fronts expand and width how thick each one is, both relative to the ring. Decay is the fade rate — raise it and the ripples die out close to the drop point, lower it and they carry all the way round. Interval is the time between drops, and setting it short relative to the decay is how you go from occasional distinct rings to a continuously rippling surface. Origin picks the drop point.

**Configuration**

| Option             | Default        | Description                                                     |
| ------------------ | -------------- | --------------------------------------------------------------- |
| Color              | `77, 171, 247` | The color of the wave fronts.                                   |
| Speed (turns/s)    | `0.25`         | How fast a front expands, in turns per second; must be above 0. |
| Width (ring share) | `0.04`         | Thickness of each front as a share of the ring (>0 to 1).       |
| Decay              | `0.5`          | Fade rate of a front; higher retires ripples sooner.            |
| Interval (s)       | `2`            | Seconds between drops; must be greater than 0.                  |
| Origin             | `0`            | Drop point as a share of the ring (0–1).                        |

![Ripple preview](patterns/ripple.webp)

---

## Audio

Audio visualises the sound a capture client streams to `POST /api/audio`. The browser does the analysis and posts frames containing 32 band magnitudes plus an overall level; the pattern keeps a peak-following value per band that jumps straight to a new peak and then falls off, so the lights track transients crisply instead of flickering at the frame rate. Because the analysis happens in the browser, any machine on the dome network with a microphone or a loopback device can become the audio source — both the landing page and the editor grow a capture panel whenever an Audio layer is enabled.

Both modes are drawn outward from the top of the ring and mirrored down both sides. In **Spectrum** mode bass sits at the top and treble at the bottom, with the 32 bands interpolated across the lights so the ring shows a smooth curve rather than hard steps. In **VU meter** mode the ring fills down from the top in proportion to overall loudness, with the light at the tip dimmed to feather the end of the meter. Gain scales the incoming signal, the noise gate rescales everything below it to silence so a quiet room stays dark, and decay controls how quickly peaks fall back — set it to zero to hold peaks indefinitely. Base hue and hue span color the display by position, so a span of 300° runs the ring through most of the spectrum and a negative span runs it backwards. The front and back frequencies narrow what the ring covers: pulling them in around the range that actually carries the music spends every light on it instead of on empty sub-bass and air.

**Configuration**

| Option          | Default    | Description                                                                 |
| --------------- | ---------- | --------------------------------------------------------------------------- |
| Mode            | `Spectrum` | `Spectrum` maps frequency bands around the ring; `VU meter` shows loudness. |
| Gain            | `1`        | Multiplier applied to the incoming signal before gating.                    |
| Noise gate      | `0.05`     | Level below which the signal reads as silence (0–1).                        |
| Decay           | `6`        | How fast a peak falls back; `0` holds it.                                   |
| Base hue        | `0`        | Hue in degrees (0–360) at the top of the ring.                              |
| Hue span        | `300`      | Degrees of hue (−360 to 360) covered from top to bottom; negative reverses. |
| Front frequency | `30`       | Frequency in Hz shown at the top of the ring.                               |
| Back frequency  | `16000`    | Frequency in Hz shown at the bottom of the ring.                            |

![Audio preview](patterns/audio.webp)

---

## Video

Video paints the ring with a live picture that a capture client streams to `POST /api/video`. The browser does all the reduction and posts a _strip_ — a single row of colors together with its width — so the capture side never needs to know how many lights the installation has, and any machine on the dome network can be the source. Both the landing page and the editor grow a capture panel whenever a Video layer is enabled, and it can either share a screen, a window or a tab, which is how a player or a VJ tool gets its output in here without a native integration, or open a camera.

The panel has two modes and a preview that draws what is being read on top of the feed. In **Strip** mode the frame collapses to its own pixel columns, so a wide, short video maps straight onto the circumference; the strip position and height sliders pick the band of the frame that gets flattened. In **Fisheye rim** mode the client samples a ring just inside a circular image and throws those colors outwards, the way an ambient backlight follows the edges of a screen: center X and Y place the circle, radius sizes it, ring width thickens it from a single circle of pixels into a band that is averaged across, and rotation drags the feed's "up" onto the top of the light ring. The radius is measured against the shorter side of the frame, so the sampled ring stays a circle on a 16:9 feed instead of stretching into an ellipse. Sampling is averaged in linear light, so a rim that mixes bright and dark patches stays lively instead of going muddy.

The pattern itself is about placing that strip and grading it. Rotation turns the strip around the ring so the picture lines up with the room, and direction flips which way it runs; between them you can match any orientation of the physical strip without moving a cable. Fit decides what happens when the strip and the ring are not the same width: Smooth interpolates between neighbouring pixels for a soft, continuous image, while Sharp takes the nearest one and keeps hard edges hard. When the strip happens to be exactly as wide as the ring and nothing is rotated, both fits land on one pixel per light. Smoothing averages the picture over time — up to half a second at the top of the range — which steadies a noisy or low-light feed at the cost of response; it is a time window rather than a rate, so it behaves the same whatever tick rate the server runs at.

Saturation pivots each color around its Rec. 709 luma, so pushing it above 1 deepens the color without changing how bright the light reads, and the default of `1.2` is a mild lift that compensates for the flattening that averaging a whole frame down to one row causes. Gamma shapes the tonal curve: above 1 it deepens the darks and lets highlights carry the image, below 1 it lifts the shadows so a dim scene still registers on the lights. To keep a base wash showing through the video rather than replacing it, pull back the shared Opacity control. The layer also fades itself: it takes about four tenths of a second to come up once frames start arriving and the same to fall away when the feed goes stale, so stopping a capture dims the ring out instead of freezing it on the last frame or cutting to black.

**Configuration**

| Option     | Default     | Description                                                                   |
| ---------- | ----------- | ----------------------------------------------------------------------------- |
| Rotation   | `0`         | Fraction of the ring to turn the strip by, to line it up with the room (0–1). |
| Direction  | `Clockwise` | Which way the strip runs around the ring.                                     |
| Fit        | `Smooth`    | Smooth interpolates between pixels; Sharp takes the nearest one.              |
| Smoothing  | `0.2`       | Temporal averaging window (0–1, up to half a second); steadies a noisy feed.  |
| Saturation | `1.2`       | Color boost around each light's luma; 1 leaves the feed as it is.             |
| Gamma      | `1`         | Above 1 deepens the darks, below 1 lifts them; must be greater than 0.        |

![Video preview](patterns/video.webp)
