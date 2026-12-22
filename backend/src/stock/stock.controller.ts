import {
  Body,
  Controller,
  Delete,
  Get,
  Param,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiQuery, ApiTags } from '@nestjs/swagger';
import { StockMutationType, UserRole } from '@prisma/client';
import {
  AuthUserPayload,
  CurrentUser,
} from '../common/decorators/current-user.decorator';
import { Roles } from '../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../common/guards/jwt-auth.guard';
import { RolesGuard } from '../common/guards/roles.guard';
import { CreateStockMutationDto } from './dto/create-stock-mutation.dto';
import { StockService } from './stock.service';

@ApiTags('Stock')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard, RolesGuard)
@Controller('stock')
export class StockController {
  constructor(private readonly stockService: StockService) {}

  @Get('summary')
  getSummary() {
    return this.stockService.getSummary();
  }

  @Get('mutations')
  @ApiQuery({ name: 'type', required: false, enum: StockMutationType })
  findAllMutations(@Query('type') type?: StockMutationType) {
    return this.stockService.findAllMutations(type);
  }

  @Post('mutations')
  @Roles(UserRole.ADMIN, UserRole.MANAGER)
  createMutation(
    @Body() dto: CreateStockMutationDto,
    @CurrentUser() user: AuthUserPayload,
  ) {
    return this.stockService.createMutation(dto, user);
  }

  @Delete('mutations/:id')
  @Roles(UserRole.ADMIN, UserRole.MANAGER)
  removeMutation(@Param('id') id: string) {
    return this.stockService.removeMutation(id);
  }
}
