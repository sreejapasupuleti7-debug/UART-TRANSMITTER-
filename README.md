# UART-TRANSMITTER-# **UART Transmitter – Week 1**

### **1. UART Frame Format**

UART (Universal Asynchronous Receiver/Transmitter) is a serial communication protocol that transfers data one bit at a time.
For this project, we use the following configuration:

- Data bits: 8

- Start bits: 1

- Stop bits: 1

- Parity: None

- Data transmission order: LSB first

<img width="1297" height="531" alt="UART_Week1_Frame" src="https://github.com/user-attachments/assets/38fb3bf0-4ccb-4016-9ee9-8c4eecbac12a" />

- Idle state: TX remains HIGH (logic 1).

- Start bit: TX goes LOW (logic 0) to indicate the beginning of a frame.

- ## Week 2 — Baud Generator
- Clock: 50,000,000 Hz (20 ns period)
- Tested baud rates: 9600 (`DIVISOR = 5208`, ~104.17 µs) and 19200 (`DIVISOR = 2604`, ~52.08 µs)
- RTL: [baud_generator.v](week2/baud_generator.v)
- Testbench: [tb_baud_generator.v](week2/tb_baud_generator.v)
- Waveforms: [9600 baud](week2/wave_9600.png), [19200 baud](week2/wave_19200.png)
-

- Data bits: 8 bits are transmitted, starting with the Least Significant Bit (LSB).

- Stop bit: TX returns HIGH (logic 1), indicating the end of the frame.

### **2. Clock Divider Calculations**

System clock frequency = 50 MHz

Formula : Clock cycles per bit = System clock frequency / Baud rate

- **For 9600 baud**

    N = 50,000,000 / 9600

    N = 5208.33

Approximately 5208 clock cycles per bit.

- **For 115200 baud**

    N = 50,000,000 / 115200

    N = 434.03

Approximately 434 clock cycles per bit.
The clock divider generates a timing pulse after the required number of system clock cycles.

### **3. Understanding Baud Rate Mismatch**

Baud rate mismatch occurs when the UART transmitter and receiver operate at different communication speeds.
For successful communication, both devices should use compatible baud rates.
If the transmitter and receiver have significantly different baud rates:

- The receiver may sample data bits at incorrect times.

- Received data may become corrupted.

- The PC terminal may display garbage characters.

- Framing errors may occur if the receiver does not detect the expected stop bit correctly.

Therefore, matching baud rates is important for reliable UART communication.

### **4. UART Transmitter Module Port Planning**

The planned UART transmitter module will use the following ports.

<img width="1268" height="780" alt="UART_Module_Port_Planning" src="https://github.com/user-attachments/assets/49287f83-5783-4b15-80c5-65bb8a8d351d" />

**INPUT PORTS**
- **clk** – Clock Input: Provides the 50 MHz clock to synchronize transmitter operations.
- **rst** – Reset Input: Resets the UART transmitter to its initial state.
- **tx_start** – Transmission Start: Initiates data transmission when the transmitter is ready.
- **din[7:0]** – Data Input: Accepts 8-bit parallel data for serial transmission, LSB first.
  
**OUTPUT PORTS**
- **tx** – Serial Data Output: Transmits the start bit, 8 data bits and stop bit serially.
- **tx_busy** – Transmission Status: Indicates whether the transmitter is currently transmitting data.

### **5. CONCLUSION**

Successfully completed Week 1 of the UART Transmitter Design project.
During this week, I covered UART fundamentals, frame structure, baud rate calculations, baud rate mismatch, and transmitter module port planning.
**Key Achievement:** Completed the fundamental design study and documentation required before RTL implementation.

BY: Pasupuleti Sreeja 

PROJECT: UART Transmitter Design

PHASE: Week 1 – Fundamentals & Planning
