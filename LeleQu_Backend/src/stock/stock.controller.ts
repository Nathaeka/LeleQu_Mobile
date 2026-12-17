import { Body, Controller, Get, Post, Query } from '@nestjs/common';
import { StockMutationType } from '@prisma/client';
import { StockService } from './stock.service';
import { CreateStockMutationDto } from './dto/create-stock-mutation.dto';

@Controller('stock')
export class StockController {
    constructor(private readonly stockService: StockService) { }

    @Get('summary')
    getSummary() {
        return this.stockService.getSummary();
    }

    @Get('mutations')
    findAllMutations(@Query('type') type?: StockMutationType) {
        return this.stockService.findAllMutations(type);
    }

    @Post('mutations')
    createMutation(@Body() dto: CreateStockMutationDto) {
        return this.stockService.createMutation(dto);
    }
}