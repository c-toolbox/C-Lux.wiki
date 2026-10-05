# Patterns

Every look in C-Lux is built by stacking pattern layers. A pattern is a small animation that paints the whole ring on every tick, together with an alpha channel that says how strongly it covers the layers beneath it. The server blends the stack from the bottom up into a single frame and pushes that frame out over Art-Net, so a finished look is usually two or three patterns on top of each other rather than one clever effect: a gradient wash for the base tone, a comet or a ripple for movement, and a sparkle on top for texture.

This page lists every pattern that ships with C-Lux, in the order they appear in the editor's _Add pattern_ menu. In addition to the options documented below, every pattern has three shared controls: a **Name**, a unique label used to identify it in the API and in saved scenes; an **Enabled** toggle, which leaves the layer in the list but skips it while blending; and **Opacity**, which scales how strongly the layer covers the ones beneath it, so any pattern can be dropped back to a hint of itself over a base wash. Every color picker also carries an alpha channel: a translucent color covers the layers beneath it only partly, exactly as if its part of the pattern had a lower opacity, and in two-color patterns the transparency is mixed along with the color. Positions, widths and speeds are expressed as fractions of the ring rather than in light counts, so a pattern keeps its look if the installation is later rebuilt with a different number of LEDs.

## Contents

- Patterns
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
  - [Plasma](#plasma)
  - [Interference](#interference)
  - [Candle](#candle)
  - [Color Temperature](#color-temperature)
  - [Wipe](#wipe)
  - [Meteors](#meteors)
  - [Fireworks](#fireworks)
  - [Rain](#rain)
  - [Lightning](#lightning)
  - [Audio](#audio)
  - [Video](#video)
- [The HTTP API](#the-http-api)
  - [Base URL and conventions](#base-url-and-conventions)
  - [Authentication](#authentication)
  - [Endpoint summary](#endpoint-summary)
  - [Pattern endpoints](#patterns-1)
  - [Scenes](#scenes)
  - [House controls](#house-controls)
  - [Debug overrides](#debug-overrides)
  - [Capture ingest](#capture-ingest)
  - [NDI](#ndi)
  - [The frame stream](#the-frame-stream)
  - [Configuration](#configuration)
- [Pattern parameters](#pattern-parameters)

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

Color is picked per sparkle rather than set once for the layer. Each one shifts the hue of the chosen color at random within a window centered on it, so the hue range is what decides the character: leave it at `0` and every sparkle ignites in exactly the chosen color, open it a little for a palette that stays within one family, or take it to the full `360°` and the ring becomes confetti, with every point a different color. The saturation and brightness of the chosen color carry over to every sparkle, so the default white stays plain white, the classic glitter look, whatever the hue range.

**Configuration**

| Option           | Default | Description                                                                |
| ---------------- | ------- | -------------------------------------------------------------------------- |
| Density (ring/s) | `0.14`  | Share of the ring igniting per second; `1` means one per light per second. |
| Decay            | `3`     | Exponential fade rate; higher fades sparkles out faster.                   |
| Color            | white   | Color of the sparkles; the hue window is centered on its hue.              |
| Hue range (°)    | `0`     | Width of that window; `0` gives one color, `360` the whole spectrum.       |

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

Gradient spreads two or more colors evenly around the ring and blends each into the next using a cosine interpolation, so neighboring colors meet without a visible join and the last color flows back into the first at the seam. With the default two colors the result is a smooth two-tone wash where each color dominates one half of the circumference; add more colors for a multi-tone wash. It is the most useful base layer in the system: opaque, quiet, and immediately more interesting than a flat fill.

The drift rate slides the whole gradient around the ring, measured in complete cycles per second, and is deliberately small by default — a tenth of a cycle per second takes ten seconds to come back around, which is slow enough that an audience registers the color changing without noticing the movement. Negative values drift the other way and zero holds the gradient still, which is what you want if you are using it to give one side of a dome a different tone from the other.

**Configuration**

| Option           | Default                          | Description                                                         |
| ---------------- | -------------------------------- | ------------------------------------------------------------------- |
| Colors           | `77, 171, 247` and `247, 77, 77` | Colors spread evenly around the ring; at least two, no upper limit. |
| Drift (cycles/s) | `0.1`                            | How fast the gradient slides around the ring; negative reverses.    |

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

## Plasma

Plasma is the demoscene effect of the same name reduced to one dimension. Three sine fields of different frequencies are summed at each light and the result is read as a hue rather than as a brightness, so the ring is always fully lit and what moves is the color itself: bands of one tone swell, fold into the next and drift apart again without ever repeating exactly. Because the drift rates are unrelated, there is no cycle length to spot, which makes it a good layer to leave running for a long time.

The color anchors the palette and the hue range decides how far the field is allowed to wander around its hue, half the range to either side. A narrow range gives a slow tidal shift within one color family, which is the setting that reads as a sophisticated wash; opening it toward `360` turns the ring into a rolling spectrum. The color's saturation and brightness carry over to the whole field, so a paler color gives a more pastel plasma. Scale is the number of bands laid around the circumference and is rounded to whole turns so the field stays continuous across the seam, while speed is the drift rate in turns per second and takes negative values to reverse it. The layer covers the lights at the color's alpha, so use that or the shared Opacity control if it should sit over something else.

**Configuration**

| Option          | Default | Description                                                          |
| --------------- | ------- | -------------------------------------------------------------------- |
| Color           | violet  | Center color of the palette; the hue range spreads around it.        |
| Hue range (°)   | `140`   | How far the hue wanders around the color's; wider gives more colors. |
| Scale (turns)   | `2`     | Number of bands around the ring; rounded to whole turns.             |
| Speed (turns/s) | `0.06`  | Drift rate in full turns per second; negative reverses.              |

![Plasma preview](patterns/plasma.webp)

---

## Interference

Interference runs two colored waves around the ring in opposite directions and lets them cross. Only the crests of each wave are lit — the troughs are clipped away rather than folded back — so instead of washing into an average the two waves keep their own identity and it is only where they overlap that their colors add up into a brighter, blended node. Those nodes are the point of the pattern: they slide around the ring at their own pace, brighten as the crests line up and vanish again as they separate.

Each wave has its own count and its own speed. The counts are rounded to whole turns so both waves close cleanly at the seam, and setting them close together — `3` and `4`, as they ship — is what gives the slow beat, since two nearby frequencies drift in and out of phase gradually. Pull them further apart for a busier, more granular texture. The speeds are in turns per second and are independent, so giving them opposite signs sends the waves toward each other and makes the nodes stand still or creep, while matching signs makes the whole interference figure travel. Unlit troughs are transparent, so whatever is underneath shows through between the crests.

**Configuration**

| Option            | Default        | Description                                                       |
| ----------------- | -------------- | ----------------------------------------------------------------- |
| Color A           | `34, 139, 230` | The color of the first wave.                                      |
| Color B           | `250, 82, 82`  | The color of the second wave.                                     |
| Waves A           | `3`            | Crests of the first wave around the ring; rounded to whole turns. |
| Waves B           | `4`            | Crests of the second wave; counts close together beat slowly.     |
| Speed A (turns/s) | `0.08`         | Travel rate of the first wave; negative reverses.                 |
| Speed B (turns/s) | `-0.05`        | Travel rate of the second wave; negative reverses.                |

![Interference preview](patterns/interference.webp)

---

## Candle

Candle gives every light its own slow, independent flicker. Each one picks a random target level, drifts toward it rather than jumping, and occasionally re-aims somewhere else, so neighbouring lights are never in step and the ring wanders the way a room full of candles does. Drifting rather than jumping is what separates it from random noise: the movement is continuous, so the eye reads unsteadiness rather than flicker.

Brightness sets the level the flicker hangs below, and flicker depth sets how far below it the dips reach — at `0` the layer is a flat fill, and near `1` the lights drop almost to black at the bottom of a dip. Flicker rate is how often each light re-aims per second, which controls the character more than anything else: a few per second is a large, lazy flame, and a high rate becomes a nervous guttering. The default color is the warm orange of a real flame, but a cold blue-white makes the same motion read as a bad fluorescent tube instead.

**Configuration**

| Option          | Default        | Description                                                   |
| --------------- | -------------- | ------------------------------------------------------------- |
| Color           | `255, 147, 41` | The color of the flame.                                       |
| Brightness      | `1`            | Level the flicker hangs below (0–1).                          |
| Flicker depth   | `0.45`         | How far each dip falls below that level (0–1).                |
| Flicker (per s) | `6`            | How often each light re-aims per second; higher is twitchier. |

![Candle preview](patterns/candle.webp)

---

## Color Temperature

Color Temperature fills the ring with a white of a chosen correlated color temperature, from the deep amber of a candle at the bottom of the range to the blue cast of overcast daylight at the top. The color comes from an approximation of the black-body locus rather than from a hand-picked RGB value, which means the whites sit where a camera and the eye expect them to and a scene lit by it looks lit rather than tinted.

It is the pattern to use for practical light: house lights between shows, a working white for a build day, or a warm base under a colored effect. Brightness dims by scaling the color itself instead of the layer's alpha, so a dimmed Color Temperature layer still fully covers what is beneath it rather than letting it bleed through — a flat, opaque floor for the stack. There is nothing to animate, so the layer costs nothing to run; fading between two temperatures is done by crossfading two of them with the shared Opacity control.

**Configuration**

| Option          | Default | Description                                                                 |
| --------------- | ------- | --------------------------------------------------------------------------- |
| Temperature (K) | `2700`  | White point in kelvin (1000–12000); 2700 K is a warm bulb, 6500 K daylight. |
| Brightness      | `1`     | Dims the white by scaling the color, so the layer stays opaque (0–1).       |

![Color Temperature preview](patterns/color-temperature.webp)

---

## Wipe

Wipe sweeps one color across the ring, then sweeps the other back over it, the transition a broadcast graphic makes. A front travels out from the origin laying down the incoming color, and once it has covered the whole circumference the two colors swap roles and the next sweep begins. It is the most deliberate pattern in the collection — there is nothing random in it — which is what makes it useful for punctuation: marking the end of a section, counting a room in, or flipping the whole installation from one state to another.

Speed is the sweep rate in turns per second, so a value of `0.3` takes a little over three seconds per pass. The hold is a pause that only happens once the ring is back to color A, so the cycle is sweep, sweep, wait rather than an even metronome, and setting it long makes each pair of wipes read as a discrete event. Blur softens the front and is worth a little of: the edges of the sweep and the seam at the origin are merged as they meet, so a wide blur turns the hard front into a travelling gradient without leaving a dip where they cross. Origin picks where each sweep starts and direction which way it runs.

**Configuration**

| Option            | Default         | Description                                              |
| ----------------- | --------------- | -------------------------------------------------------- |
| Color A           | `255, 255, 255` | The color the ring returns to, and pauses on.            |
| Color B           | `34, 139, 230`  | The color swept over it.                                 |
| Speed (turns/s)   | `0.3`           | Sweep rate in full turns per second; must be above 0.    |
| Hold (s)          | `0.5`           | Pause once the ring is back to color A.                  |
| Direction         | `Forward`       | Which way the front travels around the ring.             |
| Blur (fraction)   | `0.05`          | Width of the softened edge as a share of the ring (0–1). |
| Origin (fraction) | `0`             | Where each sweep starts, as a share of the ring (0–1).   |

![Wipe preview](patterns/wipe.webp)

---

## Meteors

Meteors launches streaks that appear at random points on the ring and run off trailing a fading tail. Where Comet is one head on a fixed path, this is a population: several are usually in flight at once, each with its own speed, tail length and color, and none of them lasts. A meteor grows its tail as it leaves rather than appearing with a full one, and once it has covered a turn the tail catches up with the head so the whole streak collapses to a point instead of blinking out.

Rate is the expected number of launches per second and is the main density control. Speed and tail set the averages, and variation is what makes the field feel natural: at `0` every meteor is identical, and toward `1` they range widely on both, with max speed capping how fast any single one can end up. The colors field takes a list and each meteor picks one at random, so a couple of related tones give a shower that is varied without being a rainbow. Direction runs them all one way or, set to Both, sends each one whichever way it likes, which reads more like a shower and less like a chase.

**Configuration**

| Option              | Default         | Description                                                       |
| ------------------- | --------------- | ----------------------------------------------------------------- |
| Colors              | `255, 255, 255` | List of colors; each meteor picks one at random.                  |
| Rate (per s)        | `1`             | Expected launches per second.                                     |
| Speed (turns/s)     | `0.4`           | Average travel rate in full turns per second; must be above 0.    |
| Max speed (turns/s) | `1`             | Upper limit for a single meteor once variation is applied.        |
| Tail (fraction)     | `0.08`          | Average trail length as a share of the ring (>0 to 1).            |
| Variation           | `0.4`           | How much speed and tail differ from one meteor to the next (0–1). |
| Direction           | `Forward`       | Forward, backward, or Both to let each meteor pick.               |

![Meteors preview](patterns/meteors.webp)

---

## Fireworks

Fireworks fires shells from a launch point and bursts them somewhere out along the ring. A shell is a small, nearly white dot with a short trail that travels for a random distance — between a sixth and half a turn — before it detonates into a pair of fronts that expand away from each other and fade as they go. Every shell picks its own hue, and because the contributions of overlapping bursts are added together rather than blended, two bursts that meet flash brighter and whiter where they cross, exactly the way real ones do.

Rate is the expected number of launches per second and is best kept low; the pattern is at its best when a burst is an event rather than a texture. Speed governs both the flight of the shells and the expansion of the fronts, so raising it makes the whole display snappier. Burst sets how far a front reaches before it is retired and decay how quickly it fades on the way, and the two together are the difference between a tight crack of light and a wide, lingering bloom. The launch point places the mortar, and saturation controls how strongly the randomly chosen hues read — pull it down for a smoke-and-sparks look rather than a color show.

**Configuration**

| Option           | Default | Description                                                |
| ---------------- | ------- | ---------------------------------------------------------- |
| Rate (per s)     | `0.6`   | Expected launches per second.                              |
| Speed (turns/s)  | `0.6`   | Shell travel and front expansion rate; must be above 0.    |
| Burst (fraction) | `0.15`  | How far a front reaches before it is retired (>0 to 1).    |
| Decay            | `1.5`   | Fade rate of a burst; higher gives a shorter flash.        |
| Launch point     | `0.5`   | Where shells are fired from, as a share of the ring (0–1). |
| Saturation       | `1`     | How strong the randomly chosen hues are (0–1).             |

![Fireworks preview](patterns/fireworks.webp)

---

## Rain

Rain drops points of light in at the top of the ring and runs them down both sides toward the bottom, so the two halves fill in the way water runs down a dome. Each drop trails a short fading tail behind it, and when it reaches the bottom it leaves a splash: a brief flash on the lowest few lights that fades at a fixed rate. Because every drop lands on the same lights, busy rain keeps a shimmer pooled at the bottom of the ring while the sides stay sparse.

Rate is the expected number of drops per second and takes the pattern from an occasional trickle to a downpour. Speed is how fast they fall, in turns per second, and trail sets how long each streak is as a share of the ring — a long trail at a high speed smears into continuous streaks, while a short one at a low speed keeps the drops as distinct points. Splash is the brightness of the landing flash and can be taken to `0` to switch it off entirely, which turns the pattern into a quieter fall with nothing collecting at the bottom.

**Configuration**

| Option           | Default        | Description                                                  |
| ---------------- | -------------- | ------------------------------------------------------------ |
| Color            | `77, 171, 247` | The color of the drops and their splashes.                   |
| Rate (drops/s)   | `4`            | Expected number of drops per second.                         |
| Speed (turns/s)  | `0.5`          | Fall rate in full turns per second; must be above 0.         |
| Trail (fraction) | `0.05`         | Length of the streak behind a drop (>0 to 1).                |
| Splash           | `0.8`          | Brightness of the flash where a drop lands; `0` disables it. |

![Rain preview](patterns/rain.webp)

---

## Lightning

Lightning strikes an arc of the ring, flashes it a few times in a quick stutter and then leaves the ring dark for an uneven wait before the next strike. Each strike picks a fresh arc and a fresh number of flashes, and the wait between strikes is drawn from an exponential distribution rather than counted off a clock, so the storm never settles into a rhythm — which is the whole point, since a regular flash reads as a fault rather than as weather.

Strikes per second is the average rate, and flashes is the upper bound on the stutter, with each strike firing a random number up to it. Coverage is how much of the ring a strike lights, though the actual arc is jittered around it so no two strikes are the same size. Fade in is how long each flash takes to swell to full brightness, and decay is how fast it then falls away — high values give the hard snap of a real bolt, lower ones a rolling sheet-lightning glow. A fade in of `0` flashes at full brightness instantly, which can be jarring in an immersive space such as a dome; even a few hundredths of a second soften the onset without losing the crack. Softness fades the arc out toward both of its ends instead of cutting off at the last light: it is the share of the arc given over to the ramp, so `0` restores a hard-edged block and larger values leave the strike with no flat section at all, just a bright core falling away on both sides.

**Configuration**

| Option              | Default         | Description                                                        |
| ------------------- | --------------- | ------------------------------------------------------------------ |
| Color               | `200, 220, 255` | The color of the flash.                                            |
| Strikes (per s)     | `0.4`           | Average strikes per second; the spacing is random.                 |
| Flashes             | `3`             | Upper bound; each strike fires a random number up to this.         |
| Fade in (s)         | `0.05`          | Time a flash takes to reach full brightness; `0` is instant.       |
| Decay               | `8`             | Fade rate of a flash; higher gives a harder snap.                  |
| Coverage (fraction) | `0.4`           | Share of the ring a strike lights, jittered per strike.            |
| Softness            | `0.35`          | Share of the arc that fades out at each end; `0` cuts off sharply. |

![Lightning preview](patterns/lightning.webp)

---

## Audio

Audio visualises the sound a capture client streams to `POST /api/patterns/:name/audio`. The browser does the analysis and posts frames containing 32 band magnitudes plus an overall level; the pattern keeps a peak-following value per band that jumps straight to a new peak and then falls off, so the lights track transients crisply instead of flickering at the frame rate. Because the analysis happens in the browser, any machine on the dome network with a microphone or a loopback device can become the audio source — the layer's add and edit dialogs in the editor have a capture panel that starts and stops it, and the capture keeps running after the dialog closes, for as long as the tab stays open. The pattern stores what to record: **System audio** asks the browser to share a screen or tab with its sound, **Input device** records a line-in, microphone or loopback device. Every Audio layer has a feed of its own, so several can follow different sources at once.

Both modes are drawn outward from the top of the ring and mirrored down both sides. In **Spectrum** mode bass sits at the top and treble at the bottom, with the 32 bands interpolated across the lights so the ring shows a smooth curve rather than hard steps. In **VU meter** mode the ring fills down from the top in proportion to overall loudness, with the light at the tip dimmed to feather the end of the meter. Gain scales the incoming signal, the noise gate rescales everything below it to silence so a quiet room stays dark, and decay controls how quickly peaks fall back — set it to zero to hold peaks indefinitely. Base hue and hue span color the display by position, so a span of 300° runs the ring through most of the spectrum and a negative span runs it backwards. The front and back frequencies narrow what the ring covers: pulling them in around the range that actually carries the music spends every light on it instead of on empty sub-bass and air.

**Configuration**

| Option          | Default        | Description                                                                 |
| --------------- | -------------- | --------------------------------------------------------------------------- |
| Source          | `System audio` | What the capture panel records: system audio or an input device.            |
| Mode            | `Spectrum`     | `Spectrum` maps frequency bands around the ring; `VU meter` shows loudness. |
| Gain            | `1`            | Multiplier applied to the incoming signal before gating.                    |
| Noise gate      | `0.05`         | Level below which the signal reads as silence (0–1).                        |
| Decay           | `6`            | How fast a peak falls back; `0` holds it.                                   |
| Base hue        | `0`            | Hue in degrees (0–360) at the top of the ring.                              |
| Hue span        | `300`          | Degrees of hue (−360 to 360) covered from top to bottom; negative reverses. |
| Front frequency | `30`           | Frequency in Hz shown at the top of the ring.                               |
| Back frequency  | `16000`        | Frequency in Hz shown at the bottom of the ring.                            |

![Audio preview](patterns/audio.webp)

---

## Video

Video paints the ring with a live picture that a capture client streams to `POST /api/patterns/:name/video`. The browser does all the reduction and posts a _strip_ — a single row of colors together with its width — so the capture side never needs to know how many lights the installation has, and any machine on the dome network can be the source. The layer's add and edit dialogs in the editor have a capture panel that starts and stops it, and the capture keeps running after the dialog closes, for as long as the tab stays open. The pattern stores where its picture comes from: a shared screen, window or tab, which is how a player or a VJ tool gets its output in here without a native integration; a camera; or an **NDI stream**, which the server receives itself as soon as the layer is enabled, from the sender named in the pattern, and retries every few seconds while that sender cannot be found. Every Video layer has a feed of its own, so several can show different sources at once.

The pattern also stores how the frame is sampled, in one of two modes, and the panel shows a preview that draws what is being read on top of the feed. The panel's sliders are part of the dialog, so the sampling can be aimed by eye: a browser capture follows them straight away, while the server's NDI receiver picks them up once the dialog is saved. In **Strip** mode the frame collapses to its own pixel columns, so a wide, short video maps straight onto the circumference; the strip position and height pick the band of the frame that gets flattened. In **Fisheye rim** mode the sampler reads a ring just inside a circular image and throws those colors outwards, the way an ambient backlight follows the edges of a screen: center X and Y place the circle, radius sizes it, ring width thickens it from a single circle of pixels into a band that is averaged across, and rim rotation drags the feed's "up" onto the top of the light ring. The radius is measured against the shorter side of the frame, so the sampled ring stays a circle on a 16:9 feed instead of stretching into an ellipse. Sampling is averaged in linear light, so a rim that mixes bright and dark patches stays lively instead of going muddy.

The pattern itself is about placing that strip and grading it. Rotation turns the strip around the ring so the picture lines up with the room, and direction flips which way it runs; between them you can match any orientation of the physical strip without moving a cable. Fit decides what happens when the strip and the ring are not the same width: Smooth interpolates between neighbouring pixels for a soft, continuous image, while Sharp takes the nearest one and keeps hard edges hard. When the strip happens to be exactly as wide as the ring and nothing is rotated, both fits land on one pixel per light. Smoothing averages the picture over time — up to half a second at the top of the range — which steadies a noisy or low-light feed at the cost of response; it is a time window rather than a rate, so it behaves the same whatever tick rate the server runs at.

Saturation pivots each color around its Rec. 709 luma, so pushing it above 1 deepens the color without changing how bright the light reads, and the default of `1.2` is a mild lift that compensates for the flattening that averaging a whole frame down to one row causes. Gamma shapes the tonal curve: above 1 it deepens the darks and lets highlights carry the image, below 1 it lifts the shadows so a dim scene still registers on the lights. To keep a base wash showing through the video rather than replacing it, pull back the shared Opacity control. The layer also fades itself: it takes about four tenths of a second to come up once frames start arriving and the same to fall away when the feed goes stale, so stopping a capture dims the ring out instead of freezing it on the last frame or cutting to black.

**Configuration**

| Option         | Default            | Description                                                                   |
| -------------- | ------------------ | ----------------------------------------------------------------------------- |
| Source         | `Screen or window` | Camera, screen or window (both captured by a browser tab), or NDI stream.     |
| Sampling       | `Fisheye rim`      | `Strip` flattens a band of the frame; `Fisheye rim` reads a circle inside it. |
| NDI source     | _empty_            | Name of the NDI sender to receive, as the capture panel lists it.             |
| Center X / Y   | `0.5`              | Center of the sampled circle, as fractions of the frame (fisheye).            |
| Radius         | `1`                | Circle radius as a fraction of half the frame's shorter side, 0–1.4.          |
| Ring width     | `0`                | Thickness of the sampled band as a fraction of the radius (fisheye).          |
| Rim rotation   | `0`                | Where light 0 reads from, as a fraction of a turn from the top (fisheye).     |
| Strip position | `0.5`              | Vertical center of the flattened band, as a fraction of the height (strip).   |
| Strip height   | `0.025`            | Height of the flattened band, 0.005–1 of the frame (strip).                   |
| Rotation       | `0`                | Fraction of the ring to turn the strip by, to line it up with the room (0–1). |
| Direction      | `Clockwise`        | Which way the strip runs around the ring.                                     |
| Fit            | `Smooth`           | Smooth interpolates between pixels; Sharp takes the nearest one.              |
| Smoothing      | `0.2`              | Temporal averaging window (0–1, up to half a second); steadies a noisy feed.  |
| Saturation     | `1.2`              | Color boost around each light's luma; 1 leaves the feed as it is.             |
| Gamma          | `1`                | Above 1 deepens the darks, below 1 lifts them; must be greater than 0.        |

![Video preview](patterns/video.webp)

---

# The HTTP API

Everything the web interface does, it does by calling a plain HTTP API on the same server, and nothing is held back for the UI's private use. A show-control system, an automation script, a stream-deck macro or a second console can drive the lights the same way: add and tune pattern layers, recall or replace scenes, pull the master blackout, dim the projector side of the dome, set the work light, feed audio or video frames to a reactive layer, and subscribe to the blended frame as it is sent to the fixtures.

This section documents every endpoint in enough detail to write a client from scratch. It is self-contained; you do not need to have read the shorter table in the project README.

## Base URL and conventions

Every endpoint lives under the `/api` prefix on the server's HTTP port (`server.port` in `config.json`, `8787` by default). In a development run the Vite dev server on port `5173` proxies `/api` through to it; in a production run the same process serves both the API and the built UI, so there is a single origin.

- **CORS** is open (`Access-Control-Allow-Origin: *`), so a browser client hosted elsewhere can call the API directly.
- **Request bodies** are JSON (`Content-Type: application/json`) unless noted otherwise. `POST /api/patterns/:name/video` takes a binary body; a missing or empty body is treated as `{}`.
- **Response bodies** are JSON, except the two binary endpoints (`GET /api/patterns/:name/ndi/preview`, and the `text/event-stream` of `GET /api/stream`). Successful calls that have nothing to return answer `204 No Content`.
- **Errors** always have the shape `{ "error": "<message>" }` with an appropriate status code. A malformed body is `400`, a missing editor token is `401`, a missing pattern or scene is `404`, an unknown path under `/api` is `404` (`{ "error": "Not found" }`), and an unexpected server fault is `500`. The message is meant to be shown to a person; do not switch on its text.
- **Names** (pattern names, scene names) are used both as map keys and as URL path segments, so URL-encode them in a path (`/api/scenes/My%20Look`). A name is trimmed of surrounding whitespace, must be 1–60 characters, and may contain only letters, numbers, spaces and the characters `-` `_` `.` `'`. The name `solid-color` is reserved (see [The solid color layer](#the-solid-color-layer)).
- **Numbers** in any request must be finite. `null`, `NaN`, `Infinity` and numeric strings are all rejected with `400`. The only strings a pattern accepts are its text parameters (such as a Video layer's `ndiSource`).
- The server keeps its state in memory. The **active pattern list is not persisted** — it survives only if saved as a scene — while **scenes and `config.json` are written to disk**. A restart clears the active patterns, every editor session token, the blackout/half-light/debug flags and the solid color layer.

## Authentication

The editor-only endpoints (marked 🔒 below) are guarded by a shared password, `server.editPassword` in `config.json`.

If the password is **empty**, protection is off entirely: every endpoint is open and the `Authorization` header is ignored. This is the default and is intended for a closed installation network.

If the password is **set**, a 🔒 endpoint needs an `Authorization: Bearer <token>` header. A token is obtained by posting the password and is valid for 12 hours or until the server restarts, whichever comes first.

| Method | Path               | Body                     | Response                                                                                                                                   |
| ------ | ------------------ | ------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------ |
| `GET`  | `/api/auth`        | —                        | `{ "authenticated": bool, "required": bool }` — whether the caller's token is currently valid, and whether a password is configured at all |
| `POST` | `/api/auth/login`  | `{ "password": string }` | `{ "token": string }`                                                                                                                      |
| `POST` | `/api/auth/logout` | — (token in header)      | `204`; the token is revoked                                                                                                                |

`POST /api/auth/login` answers `401 { "error": "Incorrect password" }` on a wrong password, `409` if no password is configured, and `429` once ten passwords have been rejected — a five-minute lockout that applies to every caller, since the password is shared. On success the token should be sent with every subsequent 🔒 request. A `401` from any endpoint means the token has expired or been invalidated (for example by a password change from the config page) and a new one must be obtained.

Endpoints **not** marked 🔒 never require a token — this includes the whole of the house-control surface (blackout, half-light, solid color), applying and unapplying scenes, the capture ingest endpoints, and the frame stream — so an operator panel works without the password.

## Endpoint summary

| Method      | Path                                  | Auth | Purpose                                      |
| ----------- | ------------------------------------- | :--: | -------------------------------------------- |
| `GET`       | `/api/patterns`                       |      | List the active pattern layers               |
| `POST`      | `/api/patterns`                       |  🔒  | Add a pattern layer                          |
| `PATCH`     | `/api/patterns/:name`                 |  🔒  | Change a pattern's parameters                |
| `PUT`       | `/api/patterns/:name/enabled`         |  🔒  | Mute or unmute a layer                       |
| `DELETE`    | `/api/patterns/:name`                 |  🔒  | Remove a layer                               |
| `POST`      | `/api/patterns/reorder`               |  🔒  | Reorder the layers (blend order)             |
| `POST`      | `/api/patterns/clear`                 |      | Remove every layer                           |
| `GET`       | `/api/scenes`                         |      | List saved scenes                            |
| `GET`       | `/api/scenes/applied`                 |      | Names of the scenes currently switched on    |
| `POST`      | `/api/scenes`                         |  🔒  | Save the active layers as a scene            |
| `POST`      | `/api/scenes/import`                  |  🔒  | Add a scene from an exported object          |
| `POST`      | `/api/scenes/reorder`                 |  🔒  | Reorder the scene list                       |
| `PATCH`     | `/api/scenes/:name`                   |  🔒  | Rename a scene                               |
| `DELETE`    | `/api/scenes/:name`                   |  🔒  | Delete a scene                               |
| `POST`      | `/api/scenes/:name/apply`             |      | Add a scene's layers to the active list      |
| `POST`      | `/api/scenes/:name/unapply`           |      | Remove a scene's layers from the active list |
| `POST`      | `/api/scenes/:name/replace`           |      | Replace the active list with a scene         |
| `GET`       | `/api/scenes/timelines`               |      | Where the running scene timelines are at     |
| `PUT`       | `/api/scenes/:name/timeline`          |  🔒  | Replace the timeline a scene is playing      |
| `DELETE`    | `/api/scenes/:name/timeline`          |  🔒  | Remove a scene's timeline                    |
| `PUT`       | `/api/scenes/:name/timeline/playback` |      | Play, pause or seek a scene's timeline       |
| `GET` `PUT` | `/api/blackout`                       |      | Read / set the master blackout               |
| `GET` `PUT` | `/api/half-light`                     |      | Read / set half-light mode                   |
| `GET` `PUT` | `/api/solid-color`                    |      | Read / set the fixed work-light layer        |
| `GET` `PUT` | `/api/debug`                          |  🔒  | Read / set the debug output overrides        |
| `POST`      | `/api/patterns/:name/audio`           |      | Feed one analysis frame to an Audio layer    |
| `POST`      | `/api/patterns/:name/video`           |      | Feed one sampled strip to a Video layer      |
| `GET`       | `/api/patterns/:name/ndi`             |      | State of a Video layer's NDI receiver        |
| `GET`       | `/api/patterns/:name/ndi/preview`     |      | Binary preview of the received NDI frame     |
| `GET`       | `/api/ndi/sources`                    |  🔒  | NDI senders visible on the network           |
| `GET`       | `/api/stream`                         |      | Server-Sent Events stream of blended frames  |
| `GET` `PUT` | `/api/config`                         |  🔒  | Read / write `config.json`                   |

## Patterns

A **pattern** is one animated layer. The server holds an ordered list of them — index 0 at the bottom of the blend, the last on top — and on every tick paints each one, composites the stack with source-over alpha, and sends the result out. The list is transient: it is lost on restart unless saved as a scene.

### The pattern object

`GET /api/patterns` returns a JSON array, one object per layer, bottom layer first:

```json
[
  {
    "name": "base wash",
    "type": "Gradient",
    "colors": [
      { "r": 77, "g": 171, "b": 247 },
      { "r": 247, "g": 77, "b": 77 }
    ],
    "speed": 0.1,
    "enabled": true,
    "opacity": 1
  },
  {
    "name": "drift",
    "type": "MovingGaussian",
    "color": { "r": 255, "g": 255, "b": 255 },
    "sigma": 0.04,
    "speed": 0.07,
    "origin": 0,
    "enabled": true,
    "opacity": 0.6
  }
]
```

Every object carries:

| Field       | Type       | Meaning                                                                                                                     |
| ----------- | ---------- | --------------------------------------------------------------------------------------------------------------------------- |
| `name`      | string     | Unique within the list; the key for `PATCH` / `DELETE` / reorder / enabled                                                  |
| `type`      | string     | The pattern type tag — one of the values in [Pattern parameters](#pattern-parameters)                                       |
| `enabled`   | bool       | A disabled layer keeps its slot but is skipped while ticking and blending                                                   |
| `opacity`   | number 0–1 | Scales the whole layer's alpha as it is composited over the layers below                                                    |
| `blendMode` | `0`–`3`    | How the layer combines with the ones below: `0` Alpha blending (default), `1` Additive, `2` Multiplication, `3` Subtraction |

plus one field per configurable parameter of that `type`. In a **response**, every color is a nested `{ "r", "g", "b", "a" }` object (channels are integers 0–255, `a` is the opacity 0–1). Wherever a color is sent, `a` is optional and defaults to `1` (opaque).

### Adding a pattern

```
POST /api/patterns    🔒
```

```json
{
  "type": "Gradient",
  "props": {
    "name": "base wash",
    "colors": [
      { "r": 77, "g": 171, "b": 247 },
      { "r": 247, "g": 77, "b": 77 }
    ],
    "speed": 0.1,
    "opacity": 1
  }
}
```

Response: `201 { "name": "base wash" }`.

Note the asymmetry between the response object and the `props` you send:

- The **primary color** — the field named `color` in the parameter tables — is sent **flattened** as top-level `r`, `g`, `b` (and optionally `a`) in `props`, not as a nested object.
- Any **secondary color** (`color2`) and any **color list** (`colors`, used by Gradient and Meteors) stay **nested** `{ "r", "g", "b" }` objects.
- `props` must include `name` and **every** parameter listed for the type (there are no server-side defaults on creation). `opacity` is optional and defaults to `1`.
- `enabled` is **not** accepted here; a new layer is always enabled. Mute it afterwards with the enabled endpoint.
- **Select** parameters (`direction`, `mode`, `fit`, …) take the numeric `value`, never the label string.
- Extra keys in `props` are ignored if their value is a number and rejected with `400` otherwise.

Errors: `400` for a missing/duplicate/invalid `name`, an unknown `type`, a missing or out-of-range parameter, or a malformed color.

### Changing a pattern

```
PATCH /api/patterns/:name    🔒
```

```json
{ "props": { "speed": 0.25, "r": 200, "opacity": 0.8 } }
```

A partial update: send only the fields that change, using the same flattening rules as on creation (primary color as `r`/`g`/`b`, `color2` nested). Every field is validated against the same range as on creation. The response is the full updated pattern object. `404` if no layer has that name.

### Muting, removing, reordering, clearing

| Call                                 | Body                    | Response                                  |
| ------------------------------------ | ----------------------- | ----------------------------------------- |
| `PUT /api/patterns/:name/enabled` 🔒 | `{ "enabled": bool }`   | the full pattern object                   |
| `DELETE /api/patterns/:name` 🔒      | —                       | `{ "name": string }`                      |
| `POST /api/patterns/reorder` 🔒      | `{ "order": string[] }` | `string[]` — the names in their new order |
| `POST /api/patterns/clear`           | —                       | `[]` — the now-empty list                 |

`order` must list every current pattern name exactly once, or the call is `400` and nothing moves. `reorder` changes the blend order (first name = bottom layer). `clear` is deliberately **not** behind the password, so an operator can drop back to a bare stage; it leaves only the solid color layer (if enabled) running.

## Scenes

A **scene** is a named, saved snapshot of a pattern stack: `{ "name": string, "patterns": [ …pattern objects… ] }`, where each entry has exactly the shape `GET /api/patterns` returns (nested colors, `enabled`, `opacity`). Scenes are persisted to `scenes.json` and are the only pattern state that outlives a restart.

Scenes are **additive** by default. The server tracks which scenes are "applied" (switched on) as a set of names; applying a scene merges its layers into the active list (a layer whose name is already present is left as it is), and unapplying removes the layers it owns unless another still-applied scene also holds them. Two scenes that share a layer therefore do not fight over it.

| Call                             | Body                    | Response             | Notes                                                                                                                                                 |
| -------------------------------- | ----------------------- | -------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| `GET /api/scenes`                | —                       | `Scene[]`            | in scene-list order                                                                                                                                   |
| `GET /api/scenes/applied`        | —                       | `string[]`           | names of the switched-on scenes, in scene-list order                                                                                                  |
| `POST /api/scenes` 🔒            | `{ "name": string }`    | `Scene[]`            | saves the current active layers under `name`, overwriting an existing scene of that name, and marks it applied                                        |
| `POST /api/scenes/import` 🔒     | a scene object          | `201 Scene[]`        | the **whole body** is the scene; every layer is re-validated and rebuilt; a name clash is resolved by appending ` 2`, ` 3`, … rather than overwriting |
| `POST /api/scenes/reorder` 🔒    | `{ "order": string[] }` | `Scene[]`            | `order` must list every scene name once                                                                                                               |
| `PATCH /api/scenes/:name` 🔒     | `{ "newName": string }` | `Scene[]`            |                                                                                                                                                       |
| `DELETE /api/scenes/:name` 🔒    | —                       | `{ "name": string }` |                                                                                                                                                       |
| `POST /api/scenes/:name/apply`   | —                       | `string[]`           | applied scene names after the change                                                                                                                  |
| `POST /api/scenes/:name/unapply` | —                       | `string[]`           |                                                                                                                                                       |
| `POST /api/scenes/:name/replace` | —                       | `string[]`           | discards the active list and rebuilds it from this scene alone; all-or-nothing, so an unusable scene leaves the current list untouched                |

The apply / unapply / replace endpoints are open (no password), so a cue system can switch looks. They answer `404` for an unknown scene name. A scene is dropped from the applied set automatically if one of its layers is later removed or edited away.

Scene changes cross-fade rather than cut, over `server.sceneTransition` seconds (see [Configuration](#configuration)).

### Timelines

A scene may carry a `timeline` that switches its layers on and off over time:

```json
{
  "duration": 30,
  "loop": true,
  "tracks": {
    "drift": [{ "start": 0, "end": 12, "fadeIn": 2, "fadeOut": 3 }]
  }
}
```

All times are in seconds. `tracks` is keyed by pattern name. A layer with a track is lit only during its clips, easing in over `fadeIn` after `start` and out over `fadeOut` before `end`; a layer without one is always lit. Clips must lie within `0`–`duration`, and their fades must fit inside them. While its timeline has it off, a layer holds its animation still. A timed layer can't be muted through the enabled endpoint (`400`).

Applying or replacing with a scene starts its timeline from `0`; every applied scene runs a clock of its own, and a layer timed by more than one takes the brightest. A one-shot timeline (`"loop": false`) stops at its end.

| Call                                      | Body                                    | Response             | Notes                                                                                                                               |
| ----------------------------------------- | --------------------------------------- | -------------------- | ----------------------------------------------------------------------------------------------------------------------------------- |
| `GET /api/scenes/timelines`               | —                                       | `TimelinePlayback[]` | `{ "scene", "timeline", "time", "playing" }` for every running timeline, in scene-list order                                        |
| `PUT /api/scenes/:name/timeline` 🔒       | a timeline object                       | `TimelinePlayback[]` | the **whole body** is the timeline; tracks may only name active layers; it reaches the saved scene with the next `POST /api/scenes` |
| `PUT /api/scenes/:name/timeline/playback` | `{ "playing"?: bool, "time"?: number }` | `TimelinePlayback[]` | `404` if the scene has no running timeline; playing a finished one-shot timeline starts it over                                     |
| `DELETE /api/scenes/:name/timeline` 🔒    | —                                       | `TimelinePlayback[]` | stops the timeline, leaving its layers always on; the next `POST /api/scenes` drops it from the saved scene                         |

Saving a scene keeps only the tracks of the layers it saves.

## House controls

These drive the operator-facing controls and are all open (no password). Each `GET` returns the current state; each `PUT` sets it and returns the new state.

### Blackout

```
GET /api/blackout          →  { "blackout": false }
PUT /api/blackout   { "blackout": true }   →   { "blackout": true }
```

A master switch that eases the whole output to black over `server.blackoutTransition` seconds and back, without stopping the animations underneath.

### Half-light

```
GET /api/half-light        →  { "halfLight": false }
PUT /api/half-light   { "halfLight": true }   →   { "halfLight": true }
```

Darkens the top of the ring — the projector side of a dome — feathered into the lit part. How much of the ring goes dark and how soft the edge is are set by `server.halfLightCoverage` and `server.halfLightFeather`; the fade takes `server.halfLightTransition` seconds.

### The solid color layer

```
GET /api/solid-color   →   { "enabled": false, "target": { "r": 77, "g": 171, "b": 247 } }
PUT /api/solid-color   { "color": { "r": 255, "g": 180, "b": 120 }, "enabled": true }
```

A single hard-coded layer beneath the whole pattern stack, driven only through this endpoint — it never appears in `GET /api/patterns` or in a saved scene, and its name `solid-color` is reserved. It is the operator's work light.

The `PUT` body has two optional fields: `color` (channels 0–255) fades the layer from whatever is currently lit to the new color over `server.solidColorTransition` seconds; `enabled` switches the layer on or off, cross-fading like a scene change. The response and `GET` report `enabled` and `target` — `target` is the color it is heading for, which during a fade is not yet what is lit.

## Debug overrides

```
GET /api/debug     🔒     →   { "suspended": false, "light": null, "color": { "r": 255, "g": 255, "b": 255 } }
PUT /api/debug     🔒
```

Temporary overrides for checking the physical wiring, behind the password because they replace what the lights show. All three `PUT` fields are optional:

| Field       | Type                             | Effect                                                                                            |
| ----------- | -------------------------------- | ------------------------------------------------------------------------------------------------- |
| `suspended` | bool                             | Blanks the output while leaving the animations running, so the show resumes in place when cleared |
| `light`     | integer 0…`nLights`−1, or `null` | Drives a single light directly and blacks out every other; `null` returns to the normal show      |
| `color`     | `{ "r", "g", "b" }` 0–255        | The color the selected light is driven with                                                       |

These overrides bypass the blackout and half-light masks and affect both the live preview and the Art-Net output. Nothing here is persisted.

## Capture ingest

The server has no sound card and no video decoder. A browser (or any client) does that work and streams the result to these endpoints, which feed the Audio and Video patterns. Every pattern has a feed of its own, addressed by the pattern's name; a name that is not a running pattern of the right type is `404`. Both are open, post-rate is expected to be around the tick rate (~30 Hz), and both answer `204` with no body. If no frame arrives for a short while — 750 ms for audio, 500 ms for video — the corresponding pattern treats the feed as gone and fades out.

### Audio — `POST /api/patterns/:name/audio`

JSON body:

```json
{ "bands": [0.0, 0.12, 0.34, "… 32 values total …"], "level": 0.4 }
```

| Field   | Type       | Meaning                                                                                                                                                       |
| ------- | ---------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `bands` | number[32] | Per-band magnitude, **exactly 32 values**, lowest frequency first. The bands are spaced logarithmically from 30 Hz to 16000 Hz. Each value is clamped to 0–1. |
| `level` | number     | Overall loudness, clamped to 0–1                                                                                                                              |

A body whose `bands` array is not length 32, or that contains a non-finite number, is `400`.

### Video — `POST /api/patterns/:name/video`

Binary body, `Content-Type: application/octet-stream`, little-endian:

```
byte 0..1   uint16   width  (number of colors in the strip, 1..1024)
byte 2..    uint8    r, g, b for each of `width` colors
```

The total body length must be exactly `2 + width * 3` bytes and at most 8 KB, or the call is `400`. A "strip" is just a row of colors; the client decides what it represents (the pixel columns of a wide frame, or the rim of a fisheye image) and the Video pattern maps it onto the ring. Carrying the width means the client never needs to know `nLights`.

## NDI

NDI is a LAN video protocol a browser cannot join, so the server runs the receivers itself: one for every enabled Video layer whose source is NDI, opening the sender the layer names, sampling it with that layer's settings and feeding that layer only. A receiver closes again once its layer is disabled, removed or switched to another source; there is no endpoint to open a source directly. A source that cannot be opened is retried every 5 seconds. These endpoints need the optional `grandi` dependency and the NDI runtime on the server — without them the endpoints still answer, reporting why in `supported` / `reason`, and calls that need the runtime return `503`.

### `GET /api/patterns/:name/ndi` — receiver state

```json
{
  "supported": true,
  "reason": null,
  "running": true,
  "source": "STUDIO (OBS)",
  "connections": 1,
  "error": null
}
```

`source` is the sender the Video layer asks for, whether or not it could be opened; a layer that asks for no NDI stream reports `running: false` and `source: null`. `connections` is how many senders are currently feeding the receiver (`0` means the source went away); `error` says why the requested source is not running, or is the last receive failure.

### `GET /api/ndi/sources` 🔒 — discovered senders

```json
[{ "name": "STUDIO (OBS)", "urlAddress": "192.168.1.20:5961" }]
```

`name` is what a Video layer stores as its `ndiSource`. `urlAddress` may be absent. Returns `503` if the NDI runtime is unavailable. Only a sender discovery has actually seen is ever opened, so a layer cannot point the receiver at an arbitrary host.

### `GET /api/patterns/:name/ndi/preview` — what the receiver sees

A binary snapshot for aiming the geometry by eye, or `204` until one has been rendered. Little-endian:

```
byte 0..1   uint16   preview width   (w)
byte 2..3   uint16   preview height  (h)
byte 4..5   uint16   strip width     (s)
byte 6..                r, g, b per pixel, w*h pixels  (the downscaled frame)
then                    r, g, b per color, s colors   (the strip sampled from it)
```

Merely requesting this is what makes the receiver spend effort rendering previews; it stops again a couple of seconds after the last request.

## The frame stream

```
GET /api/stream
```

A [Server-Sent Events](https://developer.mozilla.org/docs/Web/API/Server-sent_events) stream (`Content-Type: text/event-stream`). One `message` event per server tick (~30 Hz, `server.tickRate`), plus the current frame immediately on connect and a `:heartbeat` comment every 15 seconds to keep proxies from closing an idle connection.

Each event's `data` is a JSON array of `nLights * 3` integers, 0–255, light-major: `[r0, g0, b0, r1, g1, b1, …]`. Light 0 is the top of the ring, matching the on-screen visualizer.

This is the blend **before** the output stage: it includes the blackout fade, the half-light mask and any debug override, but **not** the per-light `server.remap` or the `output.rotation` that are applied on the way to Art-Net. A minimal browser client:

```js
const es = new EventSource('/api/stream');
es.onmessage = (e) => {
  const rgb = JSON.parse(e.data); // length nLights * 3
  // rgb[i*3 + 0..2] is light i
};
```

Any SSE-capable HTTP client works; there is no authentication on this endpoint.

## Configuration

```
GET /api/config    🔒
```

```json
{
  "settings": {
    "nLights": 142,
    "server": {
      "tickRate": 30,
      "port": 8787,
      "remap": {},
      "blackoutTransition": 1,
      "halfLightTransition": 1,
      "halfLightCoverage": 0.5,
      "halfLightFeather": 0.5,
      "solidColorTransition": 1,
      "sceneTransition": 1
    },
    "output": {
      "rotation": 180,
      "artnet": {
        "enabled": false,
        "host": "0.0.0.0",
        "port": 6454,
        "net": 0,
        "subnet": 0,
        "universe": 0,
        "startChannel": 1,
        "endChannel": 0,
        "universeSize": 512,
        "refreshRate": 40
      }
    }
  },
  "editPasswordSet": false
}
```

The edit password is never sent — only the boolean `editPasswordSet`.

```
PUT /api/config    🔒
```

Body: `{ "settings": { …the whole settings object… }, "editPassword": "optional" }`. The full `settings` object is required and validated as a unit. `editPassword` is optional: omit it to keep the current password, send an empty string to clear it (which opens the editor to everyone), send a new string to change it (which invalidates every existing token, the caller's included).

Response: `{ "settings", "editPasswordSet", "restartRequired": string[] }`. Some settings are read only at startup; changing them is written to disk but does not affect the running process, and their dotted paths are listed in `restartRequired`. Those settings are `nLights`, `server.tickRate`, `server.port`, `server.remap`, `output.rotation` and `output.artnet`. Changing `nLights` also needs the browser bundle rebuilt.

`server.remap` is an object mapping a light index (as a string key) to the index that should show its color — `{ "5": 3 }` sends light 5's color to light 3, `{ "5": -1 }` discards it. No two entries may target the same light.

## Worked example: build a look from nothing

```jsonc
// 1. unlock (only if a password is configured)
POST /api/auth/login          { "password": "hunter2" }
// → { "token": "P4x…" }        — send as `Authorization: Bearer P4x…` below

// 2. clear whatever is running
POST /api/patterns/clear
// → []

// 3. a gradient wash on the bottom
POST /api/patterns
{ "type": "Gradient",
  "props": { "name": "wash",
             "colors": [{ "r": 20, "g": 30, "b": 80 }, { "r": 80, "g": 20, "b": 60 }],
             "speed": 0.05 } }
// → 201 { "name": "wash" }

// 4. a white comet on top, at half opacity
POST /api/patterns
{ "type": "Comet",
  "props": { "name": "sweep", "r": 255, "g": 255, "b": 255,
             "speed": 0.12, "tail": 0.08, "direction": 1,
             "start": 0, "end": 0, "opacity": 0.5 } }
// → 201 { "name": "sweep" }

// 5. nudge the comet faster
PATCH /api/patterns/sweep     { "props": { "speed": 0.2 } }

// 6. keep the look
POST /api/scenes              { "name": "Opening" }

// 7. later, from a cue: bring it back and fade the room down
POST /api/scenes/Opening/replace
PUT  /api/blackout            { "blackout": true }
```

# Pattern parameters

Every pattern type and its parameters, for building `POST /api/patterns` and `PATCH /api/patterns/:name` bodies. Each parameter name is the JSON key. Ranges: **0–1**, **≥0** (non-negative), **>0** (positive), **>0…1** (positive, at most 1), **any** (any finite number, negatives allowed). A parameter with range **any** is typically a speed, where a negative value reverses direction.

Reminder: in a `props` body the field named `color` below is sent flattened as `r`, `g`, `b`; `color2` and `colors` are sent as nested `{ "r", "g", "b" }` objects; select parameters take the numeric value. All patterns also accept `opacity` (0–1, default `1`); `enabled` (default `true`) is set only via `PUT /api/patterns/:name/enabled` or carried in an imported scene. The prose descriptions of what each parameter does are in the [Patterns](#patterns) section at the top of this page.

### Static — `type: "StaticPattern"`

| Parameter | Range             | Default        |
| --------- | ----------------- | -------------- |
| `color`   | 0–255 per channel | `77, 171, 247` |
| `start`   | 0–1               | `0`            |
| `end`     | 0–1               | `1`            |

### Moving Gaussian — `type: "MovingGaussian"`

| Parameter | Range             | Default        |
| --------- | ----------------- | -------------- |
| `color`   | 0–255 per channel | `77, 171, 247` |
| `sigma`   | 0–1               | `0.04`         |
| `speed`   | any               | `0.07`         |
| `origin`  | 0–1               | `0`            |

### Sparkle — `type: "Sparkle"`

| Parameter  | Range             | Default         |
| ---------- | ----------------- | --------------- |
| `color`    | 0–255 per channel | `255, 255, 255` |
| `density`  | ≥0                | `0.14`          |
| `attack`   | ≥0                | `0`             |
| `decay`    | ≥0                | `3`             |
| `hueRange` | 0–360             | `0`             |

### Rainbow — `type: "Rainbow"`

| Parameter    | Range | Default |
| ------------ | ----- | ------- |
| `speed`      | any   | `60`    |
| `cycles`     | ≥0    | `1`     |
| `saturation` | 0–1   | `1`     |
| `value`      | 0–1   | `1`     |

### Sine Wave — `type: "SineWave"`

| Parameter    | Range             | Default        |
| ------------ | ----------------- | -------------- |
| `color`      | 0–255 per channel | `77, 171, 247` |
| `wavelength` | >0…1              | `0.14`         |
| `speed`      | any               | `0.07`         |
| `min`        | 0–1               | `0`            |
| `max`        | 0–1               | `1`            |

### Comet — `type: "Comet"`

| Parameter   | Range                              | Default         |
| ----------- | ---------------------------------- | --------------- |
| `color`     | 0–255 per channel                  | `255, 255, 255` |
| `speed`     | any                                | `0.1`           |
| `tail`      | 0–1                                | `0.06`          |
| `direction` | select: `1` forward, `-1` backward | `1`             |
| `start`     | 0–1                                | `0`             |
| `end`       | 0–1                                | `0`             |

### Bounce — `type: "Bounce"`

| Parameter | Range             | Default        |
| --------- | ----------------- | -------------- |
| `color`   | 0–255 per channel | `77, 171, 247` |
| `sigma`   | 0–1               | `0.04`         |
| `speed`   | any               | `0.1`          |

### Pulse — `type: "Pulse"`

| Parameter | Range             | Default        |
| --------- | ----------------- | -------------- |
| `color`   | 0–255 per channel | `77, 171, 247` |
| `period`  | >0                | `3`            |
| `min`     | 0–1               | `0`            |
| `max`     | 0–1               | `1`            |

### Gradient — `type: "Gradient"`

| Parameter | Range                               | Default                          |
| --------- | ----------------------------------- | -------------------------------- |
| `colors`  | 2 or more colors, 0–255 per channel | `77, 171, 247` and `247, 77, 77` |
| `speed`   | any                                 | `0.1`                            |

### Color Cycle — `type: "ColorCycle"`

| Parameter    | Range | Default |
| ------------ | ----- | ------- |
| `speed`      | any   | `30`    |
| `saturation` | 0–1   | `1`     |
| `value`      | 0–1   | `1`     |

### Fire — `type: "Fire"`

| Parameter  | Range | Default |
| ---------- | ----- | ------- |
| `cooling`  | ≥0    | `55`    |
| `sparking` | 0–1   | `0.6`   |

### Theater Chase — `type: "TheaterChase"`

| Parameter | Range             | Default         |
| --------- | ----------------- | --------------- |
| `color`   | 0–255 per channel | `255, 255, 255` |
| `spacing` | >0…1              | `0.02`          |
| `speed`   | any               | `0.05`          |

### Aurora — `type: "Aurora"`

| Parameter          | Range             | Default        |
| ------------------ | ----------------- | -------------- |
| `color` (A)        | 0–255 per channel | `43, 212, 125` |
| `color2` (B)       | 0–255 per channel | `112, 72, 232` |
| `speed`            | any               | `0.05`         |
| `scale` (curtains) | >0                | `2`            |
| `intensity`        | 0–1               | `1`            |

### Ripple — `type: "Ripple"`

| Parameter  | Range             | Default        |
| ---------- | ----------------- | -------------- |
| `color`    | 0–255 per channel | `77, 171, 247` |
| `speed`    | >0                | `0.25`         |
| `width`    | >0…1              | `0.04`         |
| `decay`    | ≥0                | `0.5`          |
| `interval` | >0                | `2`            |
| `origin`   | 0–1               | `0`            |

### Plasma — `type: "Plasma"`

| Parameter  | Range             | Default        |
| ---------- | ----------------- | -------------- |
| `color`    | 0–255 per channel | `140, 26, 255` |
| `hueRange` | 0–360             | `140`          |
| `scale`    | >0                | `2`            |
| `speed`    | any               | `0.06`         |

### Interference — `type: "Interference"`

| Parameter    | Range             | Default        |
| ------------ | ----------------- | -------------- |
| `color` (A)  | 0–255 per channel | `34, 139, 230` |
| `color2` (B) | 0–255 per channel | `250, 82, 82`  |
| `waves`      | >0                | `3`            |
| `waves2`     | >0                | `4`            |
| `speed`      | any               | `0.08`         |
| `speed2`     | any               | `-0.05`        |

### Candle — `type: "Candle"`

| Parameter    | Range             | Default        |
| ------------ | ----------------- | -------------- |
| `color`      | 0–255 per channel | `255, 147, 41` |
| `brightness` | 0–1               | `1`            |
| `depth`      | 0–1               | `0.45`         |
| `speed`      | >0                | `6`            |

### Color Temperature — `type: "ColorTemperature"`

| Parameter    | Range      | Default |
| ------------ | ---------- | ------- |
| `kelvin`     | 1000–12000 | `2700`  |
| `brightness` | 0–1        | `1`     |

### Wipe — `type: "Wipe"`

| Parameter    | Range                              | Default         |
| ------------ | ---------------------------------- | --------------- |
| `color` (A)  | 0–255 per channel                  | `255, 255, 255` |
| `color2` (B) | 0–255 per channel                  | `34, 139, 230`  |
| `speed`      | >0                                 | `0.3`           |
| `hold`       | ≥0                                 | `0`             |
| `direction`  | select: `1` forward, `-1` backward | `1`             |
| `blur`       | 0–1                                | `0.05`          |
| `origin`     | 0–1                                | `0`             |

### Meteors — `type: "Meteors"`

| Parameter   | Range                                        | Default                                |
| ----------- | -------------------------------------------- | -------------------------------------- |
| `colors`    | array of 1–16 colors                         | `[ { "r": 255, "g": 255, "b": 255 } ]` |
| `rate`      | ≥0                                           | `1`                                    |
| `speed`     | >0                                           | `0.4`                                  |
| `maxSpeed`  | >0                                           | `1`                                    |
| `tail`      | >0…1                                         | `0.08`                                 |
| `variation` | 0–1                                          | `0.4`                                  |
| `direction` | select: `1` forward, `-1` backward, `0` both | `1`                                    |

### Fireworks — `type: "Fireworks"`

| Parameter               | Range | Default |
| ----------------------- | ----- | ------- |
| `rate`                  | ≥0    | `0.6`   |
| `speed`                 | >0    | `0.6`   |
| `spread` (burst size)   | >0…1  | `0.15`  |
| `decay`                 | ≥0    | `1.5`   |
| `origin` (launch point) | 0–1   | `0.5`   |
| `saturation`            | 0–1   | `1`     |

### Rain — `type: "Rain"`

| Parameter        | Range             | Default        |
| ---------------- | ----------------- | -------------- |
| `color`          | 0–255 per channel | `77, 171, 247` |
| `rate`           | ≥0                | `4`            |
| `speed`          | >0                | `0.5`          |
| `length` (trail) | >0…1              | `0.05`         |
| `splash`         | 0–1               | `0.8`          |

### Lightning — `type: "Lightning"`

| Parameter  | Range             | Default         |
| ---------- | ----------------- | --------------- |
| `color`    | 0–255 per channel | `200, 220, 255` |
| `rate`     | >0                | `0.4`           |
| `flashes`  | 1–10              | `3`             |
| `coverage` | >0…1              | `0.4`           |
| `attack`   | ≥0 (s)            | `0.05`          |
| `decay`    | >0                | `8`             |
| `softness` | 0–1               | `0.35`          |

### Audio — `type: "Audio"`

Needs a client streaming to `POST /api/patterns/:name/audio` (see [Capture ingest](#capture-ingest)).

| Parameter                  | Range                                                    | Default        |
| -------------------------- | -------------------------------------------------------- | -------------- |
| `input`                    | select: `0` system audio, `1` input device               | `0`            |
| `mode`                     | select: `0` spectrum, `1` VU meter, `2` single frequency | `0`            |
| `gain`                     | ≥0                                                       | `1`            |
| `floor` (noise gate)       | 0–1                                                      | `0.05`         |
| `decay`                    | ≥0                                                       | `6`            |
| `hue`                      | 0–360                                                    | `0`            |
| `hueSpan`                  | −360–360                                                 | `300`          |
| `colorMode`                | select: `0` hue sweep, `1` two colors, `2` color map     | `0`            |
| `frontColor` (two colors)  | 0–255 per channel                                        | `77, 171, 247` |
| `backColor` (two colors)   | 0–255 per channel                                        | `255, 64, 129` |
| `colorMap` (color map)     | 1–16 stops `{ t, r, g, b, a? }`, `t` 0–1                 | 3 stops        |
| `frontHz`                  | 30–16000                                                 | `30`           |
| `backHz`                   | 30–16000                                                 | `16000`        |
| `hz` (single frequency)    | 30–16000                                                 | `100`          |
| `color` (single frequency) | 0–255 per channel                                        | `77, 171, 247` |

### Video — `type: "Video"`

Needs a client streaming to `POST /api/patterns/:name/video`, or the server's NDI receiver (see [Capture ingest](#capture-ingest) and [NDI](#ndi)). The capture settings are read by the layer's capture panel and NDI receiver.

| Parameter           | Range                                          | Default |
| ------------------- | ---------------------------------------------- | ------- |
| `input`             | select: `0` camera, `1` screen, `2` NDI        | `1`     |
| `ndiSource`         | text, at most 256 characters, no control chars | `""`    |
| `sampling`          | select: `0` strip, `1` fisheye rim             | `1`     |
| `centerX`           | 0–1                                            | `0.5`   |
| `centerY`           | 0–1                                            | `0.5`   |
| `radius`            | 0–1.4                                          | `1`     |
| `ringWidth`         | 0–1                                            | `0`     |
| `rotation`          | 0–1                                            | `0`     |
| `stripY`            | 0–1                                            | `0.5`   |
| `stripHeight`       | 0.005–1                                        | `0.025` |
| `offset` (rotation) | 0–1                                            | `0`     |
| `direction`         | select: `1` clockwise, `-1` counter-clockwise  | `1`     |
| `fit`               | select: `0` smooth, `1` sharp                  | `0`     |
| `smoothing`         | 0–1                                            | `0.2`   |
| `saturation`        | ≥0                                             | `1.2`   |
| `gamma`             | >0                                             | `1`     |
