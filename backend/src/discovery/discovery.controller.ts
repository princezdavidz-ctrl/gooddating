import { Controller, Get, Post, Query, Body, Req, UseGuards } from '@nestjs/common';
import { AccessTokenGuard } from '../auth/access-token.guard';
import { DiscoveryService } from './discovery.service';
import { DiscoveryQueryDto } from './dto/discovery-query.dto';
import { SwipeDto } from './dto/swipe.dto';

@Controller()
@UseGuards(AccessTokenGuard)
export class DiscoveryController {
  constructor(private readonly discovery: DiscoveryService) {}
  @Get('discovery') discover(@Req() req: any, @Query() query: DiscoveryQueryDto) {
    return this.discovery.discover(req.user.id, query.limit, query.offset);
  }
  @Post('discovery/swipes') swipe(@Req() req: any, @Body() dto: SwipeDto) {
    return this.discovery.swipe(req.user.id, dto.targetUserId, dto.action);
  }
  @Get('matches') matches(@Req() req: any) { return this.discovery.listMatches(req.user.id); }
}