MEMORY 
{
   RAM(rwx): ORIGIN =0x00000000, LENGTH = 0x10000
}
 ENTRY(rvtest_entry_point)

SECTIONS
{
  
  .text :  /* all object files from programs are loaded here*/
  {
    *(.text.init)
    *(.text)
    *(.text.*)
  }> RAM
  

  .data : 
  /*all data used in the program, Since we only have a RAM, we have Virtual Address = Load Address*/
  {
    . = ALIGN(4);
    *(.data)
    *(.data.*)
    *(.rodata*)
  } >RAM
  
  
  .bss (NOLOAD) :  /* not loaded section*/
    {
      . = ALIGN(4);
        *(.bss*)
        *(COMMON) /* global unutilized variable beyond file scope*/
    } > RAM

    STACK_SIZE = 0x1000;


  .stack (NOLOAD) : /* the stack must align to 16 bytes in compliance to the risc-V arch test*/
  {
    . = ALIGN (16); /* aligns offset (indicated by point) using ALIGN function*/
    . += STACK_SIZE;
    . = ALIGN (16);
  } >RAM
}
