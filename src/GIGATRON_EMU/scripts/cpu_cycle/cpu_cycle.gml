// Script assets have changed for v2.3.0 see
// https://help.yoyogames.com/hc/en-us/articles/360005277377 for more information
function cpu_cycle( _newstate)
{
	
	var oldstate = buffer_create( SIZE_REG, buffer_fast, 1)
	buffer_copy( _newstate, 0, SIZE_REG, oldstate, 0)
	
	var pc = buffer_peek(_newstate, REG.PC_0, buffer_u8) << 8 | buffer_peek(_newstate, REG.PC_1, buffer_u8);
    var rom_index = pc * 2;
	
	buffer_poke( oldstate, REG.IR, buffer_u8, buffer_peek(ROM, rom_index, buffer_u8));
    buffer_poke( oldstate, REG.D,  buffer_u8, buffer_peek(ROM, rom_index + 1, buffer_u8));
	
	//buffer_poke( oldstate, REG.IR, buffer_u8, buffer_peek( ROM,	512*buffer_peek( _newstate, REG.PC_0, buffer_u8)+buffer_peek(_newstate, REG.PC_1, buffer_u8), buffer_u8));
	//uffer_poke( oldstate, REG.D,  buffer_u8, buffer_peek( ROM, 512*buffer_peek( _newstate, REG.PC_0, buffer_u8)+buffer_peek(_newstate, REG.PC_1, buffer_u8) + 1, buffer_u8));
	
	var tins = buffer_peek( _newstate, REG.IR, buffer_u8) >> 5;
	var tmod = (buffer_peek( _newstate, REG.IR, buffer_u8) >> 2) & 7;
	var tbus = buffer_peek( _newstate, REG.IR, buffer_u8) & 3;
	
	var tw = 0
	
	if (tins == 6)
	{
		tw = 1
	}
	var tj = 0
	
	if (tins == 7)
	{
		tj = 1
	}
	
	var lo = buffer_peek( _newstate, REG.D, buffer_u8)
	var hi = 0;
	var toP = 0;
	var incX = 0;
	
	
	
	if(tj==0)
	{
		//#macro E(p) (tw?0:p)
		switch(tmod) 
		{
            case 0: toP = tw ? 0 : REG.AC; break;
            case 1: toP = tw ? 0 : REG.AC; lo = buffer_peek(_newstate, REG.X, buffer_u8); break;
            case 2: toP = tw ? 0 : REG.AC; hi = buffer_peek(_newstate, REG.Y, buffer_u8); break;
            case 3: toP = tw ? 0 : REG.AC; lo = buffer_peek(_newstate, REG.X, buffer_u8); hi = buffer_peek(_newstate, REG.Y, buffer_u8); break;
            case 4: toP = REG.X; break;
            case 5: toP = REG.Y; break;
            case 6: toP = tw ? 0 : REG.OUTPUT; break;
            case 7: toP = tw ? 0 : REG.OUTPUT; lo = buffer_peek(_newstate, REG.X, buffer_u8); hi = buffer_peek(_newstate, REG.Y, buffer_u8); incX = 1; break;
			
		}
	}
	
	var taddres = (hi * 256) | lo;
	
	var tB = buffer_peek( _newstate, REG.undef, buffer_u8);
	
	switch (tbus)
    {
        case 0: tB = buffer_peek( _newstate, REG.D, buffer_u8); break;
        case 1: if (!tw) { tB = buffer_peek(RAM, taddres & 0x7fff, buffer_u8);} break;
        case 2: tB = buffer_peek( _newstate, REG.AC, buffer_u8); break;
        case 3: tB = input; break;
    }
	
	if (tw)
	{
		buffer_poke( RAM, taddres & 0x7fff, buffer_u8, tB);
	}
	
	var ALU;
	
	switch (tins)
    {
        case 0: ALU = tB; break;
        case 1: ALU = buffer_peek( _newstate, REG.AC, buffer_u8) & tB; break;
        case 2: ALU = buffer_peek( _newstate, REG.AC, buffer_u8) | tB; break;
        case 3: ALU = buffer_peek( _newstate, REG.AC, buffer_u8) ^ tB; break;
        case 4: ALU = buffer_peek( _newstate, REG.AC, buffer_u8) + tB; break;
        case 5: ALU = buffer_peek( _newstate, REG.AC, buffer_u8) - tB; break;
        case 6: ALU = buffer_peek( _newstate, REG.AC, buffer_u8) break;
        case 7: ALU = buffer_peek( _newstate, REG.AC, buffer_u8) | 128 break;
    }
	
	if (toP) 
	{
		buffer_poke(oldstate, toP, buffer_u8, ALU);
	}
	
	if (incX) 
	{
		//oldState.X = newState.X + 1;
		buffer_poke( oldstate, REG.X, buffer_u8, buffer_peek( _newstate, REG.X, buffer_u8) + 1);
	}
	
	
	//oldState.PC = newState.PC + 1;
	if buffer_peek(_newstate, REG.PC_1, buffer_u8) & 255
	{
		buffer_poke( oldstate, REG.PC_0, buffer_u8, buffer_peek( _newstate, REG.PC_0, buffer_u8) + 1);
		buffer_poke( oldstate, REG.PC_1, buffer_u8, 0);
	}
	else
	{
		buffer_poke( oldstate, REG.PC_0, buffer_u8, buffer_peek( _newstate, REG.PC_0, buffer_u8));
		buffer_poke( oldstate, REG.PC_1, buffer_u8, buffer_peek( _newstate, REG.PC_1, buffer_u8) + 1);
	}
	
	//buffer_poke( oldstate, REG.PC_0, buffer_u16, buffer_peek( _newstate, REG.X, buffer_u16) + 1);

    if (tj)
    {
        if (tmod != 0)
        {
            var cond = (buffer_peek( _newstate, REG.AC, buffer_u8) >> 7) + 2 * (buffer_peek( _newstate, REG.AC, buffer_u8) == 0);
            if (tmod & (1 << cond))
			{
                buffer_poke(_newstate, REG.PC_0, buffer_u8, (buffer_peek( _newstate, REG.PC_0, buffer_u8) & 0xff00) | tB/256);
                buffer_poke(_newstate, REG.PC_1, buffer_u8,  tB&256 );
			}
        } 
		else 
		{
            //oldState.PC = (newState.Y << 8) | B;
			buffer_poke( oldstate, REG.PC_0, buffer_u8, (buffer_peek( _newstate, REG.Y, buffer_u8)) | tB);
		}
    }
	
	//return oldstate;
	buffer_copy( oldstate, 0, SIZE_REG, new_state, 0)
	
	buffer_delete(oldstate)
}