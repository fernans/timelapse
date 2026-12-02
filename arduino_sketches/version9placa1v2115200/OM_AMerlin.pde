int m_init() {
	char res[16];
	if(m_initiated == 1)

	return INIT_SUCCESS;
	m_sendCommand(":F1\r", res);
	m_sendCommand(":F2\r", res);
	m_sendCommand(":a1\r", res);
	m_sendCommand(":D1\r", res);
	m_sendCommand(":a2\r", res);
	m_sendCommand(":D2\r", res);
	m_initiated = 1;
	return INIT_SUCCESS;
}

void m_startMoving(uint8_t axis, uint8_t dir) {

	char res[16];

	if(axis == EJE_PAN) {
	  m_sendCommand(":L1\r", res);
	  if(dir == DIR_RIGHT)
	  	m_sendCommand(":G130\r", res);
	  else
	  	m_sendCommand(":G131\r", res);
	  m_sendCommand(":I1110000\r", res);
	  m_sendCommand(":J1\r", res);
	}
	else {
	  m_sendCommand(":L2\r", res);
	  if(dir == DIR_UP)
	  	m_sendCommand(":G230\r", res);
	  else
	  	m_sendCommand(":G231\r", res);
	  m_sendCommand(":I2220000\r", res);
	  m_sendCommand(":J2\r", res);		
	}
}

void m_stopMoving(uint8_t axis) {

	char res[16];

	if(axis == EJE_PAN) {
	  m_sendCommand(":L1\r", res);
	  m_sendCommand(":f1\r", res);
	}
	else {
	  m_sendCommand(":L2\r", res);
	  m_sendCommand(":f2\r", res);
	}
}



void m_driveToPosition(uint8_t axis, long position) {

	char res[16];
	char pos[6];
	char cmd[12];

	m_valToHexStr(position, pos);
	cmd[0] = ':';
	cmd[1] = 'S';
	cmd[2] = '0' + axis;
	for(int i = 0; i < 6; i++)
		cmd[i+3] = pos[i];
	cmd[9] = '\r';

	if(axis == EJE_PAN) {
	  m_sendCommand(":L1\r", res);
      //  Serial1.print("respuesta a L1 -> ");   Serial1.println(res);
	  m_sendCommand(":G100\r", res);
      //  Serial1.print("respuesta a G100 ->"); Serial1.println(res);	  
	  m_sendCommand(cmd, res);
      //  Serial1.print("respuesta a cmd ->");  Serial1.println(res);
	  m_sendCommand(":J1\r", res);
      //  Serial1.print("respuesta a J1->");      Serial1.println(res);
	}
	else {
	  m_sendCommand(":L2\r", res);
	  m_sendCommand(":G200\r", res);	  
	  m_sendCommand(cmd, res);
	  m_sendCommand(":J2\r", res);
	}
}


void m_driveToPositionBothAxis(long positionYaw, long positionPitch, uint8_t sync) {

	m_driveToPosition(EJE_PAN, positionYaw);
	m_driveToPosition(EJE_TILT, positionPitch);

	// if synchrony then wait unit both axis have stopped
	if(sync == SYNC_SYNCHRONY) {
		delay(600);
		while(m_readAxisStatus(EJE_PAN) == STATUS_RUNNING ||
					m_readAxisStatus(EJE_TILT) == STATUS_RUNNING) {
			delay(200);
		}
	}
}

  // Camera functions

void m_takePicture(int shutterTime) {
	char res[10];

	m_sendCommand(":O11\r", res);
	delay(shutterTime);
	m_sendCommand(":O10\r", res);
}
	// Status functions

long m_readAxisPosition(uint8_t axis) {
	char res[16];
	char pos[10];

	if(axis == EJE_PAN) {
	  m_sendCommand(":j1\r", res);
	}
	else {
	  m_sendCommand(":j2\r", res);
	}
	for(int i = 0; i < 6; i++)
		pos[i] = res[i+5];
	return m_parsePosVal(pos);
}

uint8_t m_readAxisStatus(uint8_t axis) {
	char res[16];

	if(axis == EJE_PAN) {
	  m_sendCommand(":f1\r", res);
	}
	else {
	  m_sendCommand(":f2\r", res);
	}
	if(res[6] == '0')
		return STATUS_STOPPED;
	else
		return STATUS_RUNNING;
}

	// Low byte is sent first (A35483 is read 8354A3).

long m_parsePosVal(char* hexStr) {
	long val = 0;
	char c = 0;

  for(int i = 5; i > 0; i = i - 2) {
    val <<= 4;
    
    c = hexStr[i-1];
      
    if( c >= '0' && c <= '9')
      val += (c - '0');
    else if( c >= 'A' && c <= 'F')
      val += (c - 'A' + 10);
    val <<= 4;
    c = hexStr[i];
    if( c >= '0' && c <= '9')
      val += (c - '0');
    else if( c >= 'A' && c <= 'F')
      val += (c - 'A' + 10);
  }
   return val;
}

void m_valToHexStr(long val, char* hexStr) {

	char hexval[16] = {'0', '1', '2', '3', '4', '5', '6', '7', '8', '9', 'A', 'B', 'C', 'D', 'E', 'F'};
	const byte* p = (const byte*)(const void*)&val;

	hexStr[0] = hexval[((*p >> 4) & 0xF)];
	hexStr[1] = hexval[*p & 0x0F];
	p++;
	hexStr[2] = hexval[((*p >> 4) & 0xF)];
	hexStr[3] = hexval[*p & 0x0F];
	p++;
	hexStr[4] = hexval[((*p >> 4) & 0xF)];
	hexStr[5] = hexval[*p & 0x0F];
}

double m_toAngle(long first, long second) {
	long distance = 0;
	distance = first - second;
	return (double)distance / (double)COMPLETE_TURN * 360.0;
}

long m_fromAngle(double angle) {
	return (long)(((double)COMPLETE_TURN / 360.0) * angle);
}


	// Communication with the Merlin mount

void m_sendCommand(const char* send, char* respose) {
  uint8_t incomingByte = 0;
  uint8_t pos = 0;
  long m_milis;
  long m_milis2;
  
  

  Serial3.print(send);
  m_milis = millis();
  m_milis2 = m_milis + 100;
  
  while (m_milis < m_milis2) {
  m_milis = millis();
  } 
  
  while (Serial3.available() > 0) {
    // read the incoming byte:
    incomingByte = Serial3.read();
    respose[pos++] = incomingByte;
  }
  respose[pos] = '\0';
}


