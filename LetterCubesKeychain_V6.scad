/*
Configurable LetterCubesKeychain
Version V5, October 2023
Written by MC Geisler (mcgenki at gmail dot com)

Have fun!

License: Attribution 4.0 International (CC BY 4.0)

You are free to:
    Share - copy and redistribute the material in any medium or format
    Adapt - remix, transform, and build upon the material
    for any purpose, even commercially.
*/

$fn=100;
debug=0;

//select one of these if you want 4 different texts
//all=""; text=["tiger","horse","zebra","otter"];
//all=""; text=["love", "kiss", "wish", "hold"];
all=""; text=["Coragem", "Vitória", "Caminho", "Destino"];
//all=""; text=["Lucy","Jake","Emma","Alex"];
//all=""; text=["Love","Hope","Life","Care"];
//all=""; text=["Print","layer","build","dream"];

//select this one if all 4 sides should have the same name

//all="Daniel";
//text=[all,all,all,all];

wall=1.5;
fontsize=8;
fontname="MS Gothic:style=Regular";
emboss=wall*.7;
cubegap=.5;

cubesize=fontsize+wall*2;
cubewidth=cubesize*.8;
cubedist=cubewidth+cubegap;
rounded=wall;

d_rod=4;
wiggle_rod=.4;
d_hole=d_rod+2*wiggle_rod;

keyringhole=5;
keyringwall=2.5;
d_keyring=keyringhole+2*keyringwall;

//----------

module rod(dia)
{
    rotate([0,90,0])
        cylinder(d=dia,h=cubewidth*2,center=true);
}

module roundedcube(size,width,rounded)
{
    s=size-2*rounded;
    w=width-2*rounded;
    hull(){
        for(x=[-w/2,w/2])
        for(y=[-s/2,s/2])
        for(z=[-s/2,s/2])
        translate([x,y,z]) sphere(r=rounded);
    }
}

module textcube(l1,l2,l3,l4)
{
    letters=[l1,l2,l3,l4];
    
    color("green")
    difference()
    {
        //cube([cubesize,cubesize,cubesize],center=true);
        roundedcube(cubesize,cubewidth,rounded);
        
        for(rot=[0:3])
            rotate([rot*90,0,0])
                translate([0,0,cubesize/2-emboss+.01])
                    linear_extrude(height=emboss)
                        #text(text=letters[rot], size=fontsize, font=fontname, halign="center", valign="center");       
                    
        rod(d_hole);        
    }
    
    rod(d_rod);
}

module endpoints(pos)
{
    if(pos==0)
    {
        translate([(cubewidth-d_keyring)/2,0,0])
        {
            translate([0,0,-cubesize/2])
                cylinder(d=d_keyring,h=cubesize/2+d_rod/2*0);

            hull()
            {
                //translate([0,0,-cubesize/2])
                //    cylinder(d=cubesize,h=.1);

                difference()
                {
                    translate([0,0,-cubesize/2])
                        cylinder(d=d_keyring,h=cubesize/2+d_rod/2*0);
                    
                    translate([-d_keyring,-d_keyring/2,-d_keyring/2-.1])  
                        cube([d_keyring,d_keyring,d_keyring]);
                }
                 
                translate([keyringhole/2,0,0])    
                    rotate([0,90,0])
                        cylinder(d=d_rod,h=cubesize/2-keyringhole/2);
            }
        }
    }
    else
    {
        endround=cubesize*1.25;
        
        intersection()
        {
            sphere(d=endround);
            translate([(endround-cubewidth)/2,0,0])
                cube([endround,cubesize,cubesize],center=true);
        }
    }
}

module letterkeyring()
{
    difference()
    {
        for(i=[-1:len(text[0])])
        {
            translate([(i+1)*cubedist,0,0]) 
            {
                if (i>=0 && i<len(text[0]))
                {
                    textcube(text[0][i],text[1][i],text[2][i],text[3][i]);
                }
                else
                {
                    endpoints(i+1);
                }
            }
        }
        
        //hole
        translate([(cubewidth-d_keyring)/2,0,0])
            cylinder(d=keyringhole,h=cubesize*1.1,center=true);
    }
}

difference()
{
    letterkeyring();    
    if(debug==1)
        translate([-10,-12,0])cube([100,12,12]);
}