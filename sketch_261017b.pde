//  CLASS  
class Distraction {
  String date;
  String time;
  String app;
  int duration;
  String trigger;
  
  // Position and physics variables
  float x, y;
  float speedY;
  float circleSize;
  color col;

  // --- CONSTRUCTOR ---
  Distraction(String d, String t, String a, int dur, String trig) {
    date = d;
    time = t;
    app = a;
    duration = dur;
    trigger = trig;
    
    // Size based on duration
    circleSize = duration * 5; 
    if (circleSize < 20) circleSize = 20; 

    
    x = random(100, width - 100);
    y = height + random(100, 500); 
    
    // Bigger circles move slower (SCAMPER: Adapt)
    speedY = map(circleSize, 20, 200, 3.0, 0.5); 
    
    // Set color based on trigger
    if (trigger.equals("Notification")) {
      col = color(0, 150, 255); // Blue
    } else if (trigger.equals("Boredom")) {
      col = color(255, 100, 0); // Orange
    } else if (trigger.equals("Habit")) {
      col = color(200, 0, 200); // Purple
    } else {
      col = color(100); // Grey
    }
  }

  // Update position (move up)
  void update() {
    y -= speedY; 
    
    // Reset to bottom when it goes off top
    if (y < -circleSize) {
      y = height + circleSize;
      x = random(100, width - 100); 
    }
  }

  // Draw ONLY the circle ( no text will be inside)
  void display() {
    fill(col, 200); 
    noStroke();
    ellipse(x, y, circleSize, circleSize);
  }
  
  // --- THE HOVER LOGIC ---
  //  checks if the mouse is over the bubble and displays the given info
  void showDetails() {
    float d = dist(mouseX, mouseY, x, y);
    
    // If mouse is inside the circle
    if (d < circleSize / 2) {
      
      //  Draw a white box to hold the text
      fill(255);
      stroke(0);
      strokeWeight(1);
      // Box is 220px wide and 80px tall
      rect(x + (circleSize/2) + 10, y - 40, 220, 80, 5); 
      
      //  Draw the text inside the box from given csv file
      fill(0); // Black text
      noStroke();
      textAlign(LEFT, TOP);
      textSize(12);
      
      float textX = x + (circleSize/2) + 20;
      float textY = y - 30;
      
      text("Date: " + date, textX, textY);
      text("Time: " + time, textX, textY + 15);
      text("App: " + app, textX, textY + 30);
      text("Duration: " + duration + " mins", textX, textY + 45);
      text("Trigger: " + trigger, textX, textY + 60);
    }
  }
}

// --- GLOBAL VARIABLES ---
Table myData;
ArrayList<Distraction> distractions; 
int totalMins = 0;

void setup() {
  size(1000, 1200);
  
  myData = loadTable("distraction_data.csv", "header");
  
  if (myData == null) {
    println("ERROR: Could not load the CSV file."); // if can't find CSV file
    return;
  }
  
  distractions = new ArrayList<Distraction>();
  
  // Create objects from CSV
  for (int i = 0; i < myData.getRowCount(); i++) {
    String date = myData.getString(i, 0);
    String time = myData.getString(i, 1);
    String app = myData.getString(i, 2);
    int dur = myData.getInt(i, 3);
    String trigger = myData.getString(i, 4);
    
    Distraction d = new Distraction(date, time, app, dur, trigger);
    distractions.add(d);
    
    totalMins += dur;
  }
}

void draw() {
  background(20); 
  
  // Draw Title
  fill(255);
  textAlign(LEFT, TOP);
  textSize(24);
  text("Total Distraction Time: " + totalMins + " mins", 20, 20);
  textSize(14);
  text("Hover over any bubble to see the Date, Time, and full details.", 20, 50);

  // Loop through objects
  for (Distraction d : distractions) {
    d.update(); // Move
    d.display(); // Draw circle
    
    // Check hover AFTER drawing the circle so the box appears on top
    d.showDetails(); 
  }
}
