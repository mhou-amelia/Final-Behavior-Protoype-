ArrayList<Particle> particles = new ArrayList<Particle>();
PImage img;

int step = 5;
float mouseForce = 120;

void setup() {
  size(1000, 700);
  background(2, 4, 10);
  smooth(4);
  selectInput("Choose an image:", "imageSelected");
}

void draw() {
  // dark transparent background for soft trails
  noStroke();
  fill(2, 4, 10, 45);
  rect(0, 0, width, height);

  for (Particle p : particles) {
    p.update();
    p.display();
  }

  fill(255, 180);
  textSize(14);
  text("Click or press U to upload another image", 20, height - 20);
}

void mousePressed() {
  selectInput("Choose an image:", "imageSelected");
}

void keyPressed() {
  if (key == 'u' || key == 'U') {
    selectInput("Choose an image:", "imageSelected");
  }
}

void imageSelected(File selection) {
  if (selection == null) return;

  img = loadImage(selection.getAbsolutePath());

  // keep image at a reasonable size
  img.resize(620, 0);

  createParticlesFromImage();
  background(2, 4, 10);
}

void createParticlesFromImage() {
  particles.clear();

  float offsetX = (width - img.width) / 2;
  float offsetY = (height - img.height) / 2;

  img.loadPixels();

  for (int y = 0; y < img.height; y += step) {
    for (int x = 0; x < img.width; x += step) {

      color c = img.get(x, y);
      float b = brightness(c);
      float s = saturation(c);

      // Skip very white background areas
      // This prevents the image from becoming one big white block
      if (b > 245 && s < 40) {
        continue;
      }

      // Skip very dark pixels
      if (b < 20) {
        continue;
      }

      float px = offsetX + x;
      float py = offsetY + y;

      particles.add(new Particle(px, py, c, b));
    }
  }

  println("Particles: " + particles.size());
}

class Particle {
  PVector pos;
  PVector origin;
  PVector vel;
  color c;
  float brightnessValue;
  float seed;

  Particle(float x, float y, color col, float b) {
    origin = new PVector(x, y);
    pos = origin.copy();

    // start with a tiny offset so it feels alive
    pos.x += random(-2, 2);
    pos.y += random(-2, 2);

    vel = new PVector(0, 0);
    c = col;
    brightnessValue = b;
    seed = random(1000);
  }

  void update() {
    PVector mouse = new PVector(mouseX, mouseY);
    float d = dist(pos.x, pos.y, mouse.x, mouse.y);

    // mouse interaction
    if (d < mouseForce) {
      PVector away = PVector.sub(pos, mouse);
      away.normalize();

      float strength = map(d, 0, mouseForce, 2.2, 0);
      away.mult(strength);
      vel.add(away);
    }

    // soft return to image shape
    PVector back = PVector.sub(origin, pos);
    back.mult(0.018);
    vel.add(back);

    // flowing movement
    float n = noise(
      origin.x * 0.004,
      origin.y * 0.004,
      frameCount * 0.006 + seed
    );

    float angle = n * TWO_PI * 2.5;
    PVector flow = PVector.fromAngle(angle);

    // slight horizontal drift like flowing light
    flow.x += 0.25;
    flow.mult(0.18);

    vel.add(flow);

    // keep motion soft
    vel.mult(0.88);

    pos.add(vel);
  }

  void display() {
    float r = red(c);
    float g = green(c);
    float b = blue(c);

    // reduce brightness so it doesn't explode into white
    r *= 0.75;
    g *= 0.75;
    b *= 0.75;

    noStroke();

    // very soft outer glow
    fill(r, g, b, 18);
    ellipse(pos.x, pos.y, 5, 5);

    // small bright center
    fill(r, g, b, 120);
    ellipse(pos.x, pos.y, 1.6, 1.6);

    // short flowing streak
    stroke(r, g, b, 55);
    strokeWeight(0.6);
    line(pos.x, pos.y, pos.x - vel.x * 6, pos.y - vel.y * 6);
  }
}
