#include <stdio.h>
#include <stdlib.h>
#include "xil_io.h"
#include "xil_types.h"
#include "sleep.h"
#include "xuartps_hw.h"
#include "xparameters.h"

/* Base address names differ between Vitis versions */
#if defined(XPAR_AXI_GPIO_0_BASEADDR)
  #define GPIO_AB_BASE   XPAR_AXI_GPIO_0_BASEADDR   /* axi_gpio_0: A (ch1), B (ch2) outputs */
  #define GPIO_SUM_BASE  XPAR_AXI_GPIO_1_BASEADDR   /* axi_gpio_1: SUM input */
#elif defined(XPAR_XGPIO_0_BASEADDR)
  #define GPIO_AB_BASE   XPAR_XGPIO_0_BASEADDR
  #define GPIO_SUM_BASE  XPAR_XGPIO_1_BASEADDR
#else
  #error "Check xparameters.h for the AXI GPIO base address names"
#endif

// Only 128 location (actually 4x32 bits only,or 4 x 4 bytes = 16 bytes)
#define MY_REG_TEST_BASE XPAR_AXI4_LITE_TEST_0_BASEADDR

/* AXI GPIO register offsets */
#define GPIO_DATA   0x00   /* channel 1 data */
#define GPIO_TRI    0x04   /* channel 1 direction (0 = output) */
#define GPIO2_DATA  0x08   /* channel 2 data */
#define GPIO2_TRI   0x0C   /* channel 2 direction */

static u32 pl_add(u32 a, u32 b)
{
    Xil_Out32(GPIO_AB_BASE + GPIO_DATA,  a);
    Xil_Out32(GPIO_AB_BASE + GPIO2_DATA, b);
    /* Adder is combinational, so the result is valid right away.
       Add a short delay here if you later pipeline the adder. */
    return Xil_In32(GPIO_SUM_BASE + GPIO_DATA);
}

int main(void)
{
    xil_printf("Hello world! ZYNQ7000 is running\r\n");
    
    /* Make both channels of GPIO 0 outputs */
    Xil_Out32(GPIO_AB_BASE + GPIO_TRI,  0x00000000);
    Xil_Out32(GPIO_AB_BASE + GPIO2_TRI, 0x00000000);

    while(1){

      // xil_printf("PL adder test\r\n");
      
      if (XUartPs_IsReceiveData(STDIN_BASEADDRESS)) {
          char c = XUartPs_RecvByte(STDIN_BASEADDRESS);
          xil_printf("Command received: %c\r\n", c);
          Xil_Out8(MY_REG_TEST_BASE, c);
      }

      const u32 tests[][2] = {
          {0, 0}, {1, 2}, {1234, 4321}, {0xFFFFFFFF, 1}, {100000, 250000}
      };

      for (unsigned i = 0; i < sizeof(tests) / sizeof(tests[0]); i++) {
          u32 a = tests[i][0], b = tests[i][1];
          u32 hw = pl_add(a, b);
          u32 sw = a + b;
          // xil_printf("%u + %u = %u (expected %u) %s\r\n",
                    // a, b, hw, sw, (hw == sw) ? "PASS" : "FAIL");
      }
    }
    return 0;
}