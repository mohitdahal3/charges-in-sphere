class Particle{
  float phi;
  float theta;
  float r;
  
  PVector velocity;
  PVector acceleration;

  
  Particle(float phi , float theta){
    this.phi = phi;
    this.theta = theta;
    
    this.r = 2.5;
    
    this.velocity = new PVector(0,0,0);
    this.acceleration = new PVector();

  }
  
  
  void update(){ 
    correctAcceleration();
    
    correctVelocity();
    this.velocity.add(this.acceleration);
    
    correctVelocity();
    this.velocity.mult(1 - dampening);
    
    PVector pos = sphToRec(radius , this.phi , this.theta);
    
    pos.add(this.velocity);
    
    PVector sphericalPosition = recToSph(pos.x , pos.y , pos.z);
    
    this.phi = sphericalPosition.y;
    this.theta = sphericalPosition.z;
    
    this.phi %= TWO_PI;
    this.theta %= TWO_PI;
    
    this.acceleration.mult(0);
  }
  
  
  void show(){
    fill(255, 51, 51);
    noStroke();
    
    PVector pos = sphToRec(radius , this.phi , this.theta); 
    
    pushMatrix();
    
    translate(pos.x , pos.y , pos.z);
    sphere(this.r);
    
    popMatrix();
    
    if(showLines){
      strokeWeight(2);
      stroke(0);
      line(0,0,0,pos.x,pos.y,pos.z);
    }
    
  }
  
  void applyForce(PVector f){
    this.acceleration.add(f);
  }
  
  void correctAcceleration(){
    PVector pos = sphToRec(radius , this.phi , this.theta);
    
    float projMag = (PVector.dot(pos , this.acceleration))/(pos.mag());
    PVector proj = pos.copy().setMag(projMag);
    
    this.acceleration.sub(proj);
  }
  
  void correctVelocity(){
    PVector pos = sphToRec(radius , this.phi , this.theta);
    
    float projMag = (PVector.dot(pos , this.velocity))/(pos.mag());
    PVector proj = pos.copy().setMag(projMag);
    PVector orth = PVector.sub(this.velocity , proj);
    
    orth.setMag(this.velocity.mag());
    
    this.velocity = orth.copy();
  }
  
  void repel(Particle other){
    PVector thisPos = sphToRec(radius , this.phi , this.theta);
    PVector otherPos = sphToRec(radius , other.phi , other.theta);
    PVector d = PVector.sub(thisPos , otherPos);
    
    float dist = d.mag();
    
    if(dist < smallestSeparationThreshold){
      dist = smallestSeparationThreshold;
    }
        
    float forceMag = 100/pow(dist , 2);
    
    this.applyForce(d.copy().setMag(forceMag));
    other.applyForce(d.copy().setMag(-forceMag));
  }
  
}
