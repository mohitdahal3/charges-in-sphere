import java.util.Collections;

float cRadius;  // Radius of the sphere where camera lies
float cTheta;
float cPhi;

float radius;  // Radius of the ball

float smallestSeparationThreshold;
float dampening;

ArrayList<Particle> particles;
ArrayList<Float> angles;

boolean showSphere;
boolean showLines;
boolean showAxes;
boolean showAngles;
boolean showBox;

int initialParticles;

void setup(){
  size(1800,900,P3D);
  //fullScreen(P3D);
  cRadius = 200;
  cTheta = PI/4;
  cPhi = PI/4;
  
  radius = 75;
  
  smallestSeparationThreshold = 25;
  dampening = 0.01;
  
  
  particles = new ArrayList<Particle>();
  
  angles = new ArrayList<Float>();
  
  initialParticles = 80;
  
  showSphere = true;
  showLines = true;
  showAxes = false;
  showAngles = true;
  showBox = false;
  
  for(int i = 0; i < initialParticles; i++){
    float phi = random(TWO_PI);
    float theta = random(PI);
    
    particles.add(new Particle(phi , theta));
  }
}

void draw(){
  angles.clear();
  background(150);
  
  PVector pos = sphToRec(cRadius , cPhi, cTheta);
  camera(width/2 + pos.x , height/2 + pos.y , pos.z , width/2 , height/2 , 0 , 0 , 0 , -1);
  
  translate(width/2 , height/2 , 0);
  
  
  
  ambientLight(255,255,255);
    
  
  if(showAxes){
    strokeWeight(5);
    stroke(255, 96, 3);
    line(0,0,0 , 80 , 0 , 0);
    
    stroke(63, 250, 30);
    line(0,0,0 , 0 , 80 , 0);
    
    stroke(201, 8, 255);
    line(0,0,0 , 0 , 0 , 80);
  }
  
  if(showBox){
    strokeWeight(4);
    stroke(0);
    noFill();
    box(20);
  }
  

  if(showSphere){
    noFill();
    strokeWeight(2);
    stroke(100 , 80);
    
    pushMatrix();
    rotateX(PI/2);
    sphere(radius);
    popMatrix();
  }

  for(int i = 0; i < particles.size(); i++){
    for (int j = i + 1; j < particles.size(); j++){
      Particle p1 = particles.get(i);
      Particle p2 = particles.get(j);
      
      p1.repel(p2);
      
      PVector pos1 = sphToRec(radius , p1.phi , p1.theta);
      PVector pos2 = sphToRec(radius , p2.phi , p2.theta);
      
      float val = constrain(PVector.dot(pos1 , pos2)/(pos1.mag() * pos2.mag()) , -1 , 1);
      
      angles.add(57.2958 * acos(val));
    }
  }
  
  for(Particle particle : particles){
    particle.update();
    particle.show();
  }
  
  camera();
  if(showAngles){
    fill(0);
    textAlign(LEFT , TOP);
    textSize(35);
    text("Angles:" , 20 , 20);
    
    Collections.sort(angles);
    
    float lastAngle = 0;
    boolean firstTry = true;
    
    float yValue = 55;
    textSize(25);    
    
    for(float angle : angles){
      if(firstTry || (angle - lastAngle) > 10){
        firstTry = false; 
        lastAngle = angle;
        text(String.format("%.2f" , angle) , 20 , yValue);
        yValue+=25;
      }
    }
    
  }
  
  
  fill(0);
  textAlign(RIGHT , TOP);
  textSize(35);
  text(String.format("Number of Particles: %d" , particles.size()) , width - 20 , 20);
  
  
  
}

PVector sphToRec(float r , float phi , float theta){
  float x = r * sin(theta) * cos(phi);
  float y = r * sin(theta) * sin(phi);
  float z = r * cos(theta);
  
  return new PVector(x,y,z);
}

PVector recToSph(float x , float y , float z){
  PVector up = new PVector(0,0,1);
  PVector xAxis = new PVector(1,0,0);
  
  PVector pos = new PVector(x,y,z);
  PVector flatPos = new PVector(x,y,0);
  
  float theta = acos( (PVector.dot(up , pos))/(up.mag() * pos.mag()) );
  float phi = acos( (PVector.dot(xAxis , flatPos))/(xAxis.mag() * flatPos.mag()) );
  
  if(y < 0){
    phi = TWO_PI - phi;
  }
  
  float r = pos.mag();
  
  return new PVector(r,phi,theta);
  
}

void mouseDragged(){
  float dx = mouseX - pmouseX;
  float dy = mouseY - pmouseY;
  
  cPhi += dx * 0.001;
  cTheta -= dy * 0.001;
}

void keyPressed(){
  if(key == 'p'){
    float phi = random(TWO_PI);
    float theta = random(PI);
    
    particles.add(new Particle(phi , theta));
  }else if(key == 's'){
    showSphere = !showSphere;
  }else if(key == 'a'){
    showAxes = !showAxes;
  }else if(key == 'l'){
    showLines = !showLines;
  }else if(key == 'x'){
    particles.clear();
  }else if(key == 'n'){
    showAngles = !showAngles;
  }else if(key == 'b'){
    showBox = !showBox;
  }
}
