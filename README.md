# SystemVerilog Traffic Light FSM Controller

## Summary
This repository contains a synchronous finite state machine (FSM) to control car and pedestrian traffic lights at an intersection. It was implemented in SystemVerilog and tested using XilinxVivado before being synthesized onto a Xilinx Spartan-7 FPGA board. This FSM features a pedestrian and reset button, a mechanical switch debouncer, and a 100MHz-to-1Hz clock divider for the countdown timers.

## Hardware Top-Level Hierarchy
* 'top_traffic.sv' (Top-Level Module Connector)
	* 'reset.sv' (Reset Controller)
	* 'button.sv' (Mechanical Switch Debouncer & Edge Detector)
	* 'timer.sv' (100MHz-to-1Hz Clock Divider)
	* 'traffic_fsm.sv' (FSM Control Logic)

## Finite State Machine Specifications
The FSM includes four states with the following outputs and time spans.
| State | Output (L2, L1, L0) | Duration | Description |
| :--- | :--- | :--- | :--- |
| **GREEN** | '001' | 50s | Car and pedestrian lights are green and red, respectively |
| **YELLOW** | '011' | 5s | Car and pedestrian lights are yellow and red, respectively |
| **RED** | '010' | 55s | Car and pedestrian lights are both red |
| **REDX** | '110' | 55s | Car and pedestrian lights are red and green, respectively |

The FSM will cycle sequentially through 'GREEN', 'YELLOW', and 'RED' without any user inputs. If the pedestrian button is pressed, signalling a pedestrian waiting to cross, the FSM will go to state 'REDX' after the next 'YELLOW' state. If the pedestrian button is pressed during the 'GREEN' state, and the remaining time is above 15 seconds, it will shorten it to 15 seconds.
The outputs L2, L1, and L0 are for the LED lights on the FPGA board. L1 and L0 correspond to red and green for the traffic LED, whereas L2 and ~L2 corresponds to red and green for the pedestrian traffic LED. When both L1 and L0 are on, so red and green, the LED outputs a yellow color.

## Simulation & Verification
The core logic was verified using a behavioral testbench ('tb_traffic_fsm.sv'). The simulation proves the switching of states, IO's, and countdown timers working flawlessly.

![Simulation Waveform](docs/simulation.png)
*Simulation Waveform*

## Implementation
* **Language:** SystemVerilog (IEEE 1800-2012)
* **Target Device:** Xilinx Spartan-7 (XC7S25-CSGA324)
* **Toolchain:** Xilinx Vivado (2025.2)
* **Base Clock:** 100MHz

## Challenges & Takeaways
* **Simulation Debugging:** During testbench simulation, I discovered the countdown timer, 'countdown' that should have been decrementing every second, 'second_tick,' was staying fixed. The original testbench used absolute delays to drive both the clock and 'second_tick' HIGH. This caused a problem where both the clock and 'second_tick' are driven HIGH at the same time, causing an issue known as delta cycle race condition. Because simultaneous blocking assignments are unpredictable, the simulator arbitrarily evaluated the clock edge before 'second_tick.' This meant at the clock's rising edge, 'second_tick' was still registered as LOW, therefore 'countdown' did not update. To fix this, I redesigned the testbench so that rather than only using absolute delays, the 'second_tick' was driven relative to the clock's falling edge. What happens now is after four falling edges of the clock, 'second_tick' becomes HIGH, allowing for the next clock rising edge to properly register it and update 'countdown.' The next falling edge of the clock causes 'second_tick' to go LOW, and the process repeats. This mimics the 'second_tick' every 100ns I was going for while making sure no race conditions arise.
Ultimately, this was just a simulation testbench, so the synthesized design would have actually worked, but I believe the ability to accurately write tests and validate designs is an instrumental process that cannot be skimmed over.
* **Asynchronous Button:** The design of this traffic FSM was originally supposed to cycle between three states with no user input other than a reset button. However, I wanted to challenge myself so I decided to add a pedestrian button that works similarly to those in the real world. The idea was to have it so when someone presses the button, they have to wait until the next time the car traffic light turns red to be able to walk. My original plan was to add more states to address this, however, that would mean four more states, three of which would only track if the button was pressed. The solution, which only involves one extra state, was to have an external piece of logic that would be HIGH if the button was pressed, and then go back to LOW once the pedestrian traffic light turns on.
Ultimately, my main takeaway was that I do not have to use a single, giant FSM. Rather, I can use parallel processes for different purposes. The main FSM controls logic and states, while the smaller parallel register tracks user input.

## Final Image
Here's an image I took at the very end after synthesizing onto the FPGA board. The left LED is the pedestrian traffic light and the right LED is the car traffic light. I had previously pressed the pedestrian button to test it.
![Synthesized Onto Board](docs/image.png)
*FPGA Image*
