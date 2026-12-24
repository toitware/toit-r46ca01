// Copyright (C) 2026 Toit contributors.
// Use of this source code is governed by a Zero-Clause BSD license that can
// be found in the EXAMPLES_LICENSE file.

/**
Tests the driver without hardware, with a simulated board on a TCP socket.
*/

import expect show *
import log
import modbus
import net
import r46ca01

main:
  log.set-default (log.default.with-level log.INFO-LEVEL)

  network := net.open
  server := network.tcp-listen 0
  raw := 0
  task --background::
    socket := server.accept
    while request := socket.in.read:
      // Answer all requests with the raw value.
      socket.out.write #[request[0], request[1], 0, 0, 0, 5, request[6], 3, 2, raw >> 8, raw & 0xff]

  socket := network.tcp-connect "localhost" server.local-address.port
  bus := modbus.Modbus.tcp socket
  sensor := r46ca01.R46ca01 (bus.station r46ca01.R46ca01.DEFAULT-UNIT-ID)

  raw = 215
  expect-equals 21.5 sensor.read-temperature
  raw = 0xffff - 104
  expect-equals -10.5 sensor.read-temperature
  raw = 0x8000
  expect-throw "NO_DS18B20_OR_ERROR": sensor.read-temperature
