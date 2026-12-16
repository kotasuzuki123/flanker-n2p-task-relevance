  %triger
  com=IOPort('OpenSerialPort','/dev/ttyUSB0');
  IOPort('ConfigureSerialPort',com,'DTR=1');