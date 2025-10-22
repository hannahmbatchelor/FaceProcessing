function [velocity,wheel_on,wheel_off] = rotaryEncoderVelocity(wheel1,wheel2)

w = gausswin(1250);
w = w/sum(w);
wheelRadius = 15/2;

minLen = min(length(wheel1),length(wheel2));
wheel1StateVect = wheel1(1:minLen) > 3.3/2;
wheel2StateVect = wheel2(1:minLen) > 3.3/2;


key = zeros(1,4);
key(2) = 1;
key(3) = 3;
key(4) = 2;

wrap = key(wheel1StateVect+1+(wheel2StateVect*2));
unwrap = diff(wrap);

unwrap(unwrap<=-3)= unwrap(unwrap<=-3) + 4;
unwrap(unwrap>=3)= unwrap(unwrap>=3)- 4;

radianDistance = cumsum(unwrap)*2/180*pi;
cmDistance = radianDistance*15/2;

%disp(cmDistance(end))
if cmDistance(end) > 0
    cmDistance = -cmDistance;
end

velocity = -conv(diff(cmDistance)*5000,w,'same');

state_vect = velocity > 3; %had it as 0.1
state_vect(1) = 0;
wheel_on = find(diff(state_vect)==1)+1;
wheel_off = find(diff(state_vect)==-1)+1;

end
