import { Body, Controller, Delete, Get, Param, ParseUUIDPipe, Post, Put, Req, UseGuards } from '@nestjs/common';
import { AccessTokenGuard } from '../auth/access-token.guard';
import { ProfilesService } from './profiles.service';
import { UpdateProfileDto } from './dto/update-profile.dto';
import { UpdateFaithDto } from './dto/update-faith.dto';
import { UpdatePreferencesDto } from './dto/update-preferences.dto';
import { UpdateSettingsDto } from './dto/update-settings.dto';
import { CreateBlockDto } from './dto/create-block.dto';

@Controller('api/v1/profile/me')
@UseGuards(AccessTokenGuard)
export class ProfilesController {
  constructor(private readonly profiles: ProfilesService) {}
  @Get() getMe(@Req() req: any) { return this.profiles.getMe(req.user.id); }
  @Put() updateProfile(@Req() req: any, @Body() dto: UpdateProfileDto) { return this.profiles.updateProfile(req.user.id, dto); }
  @Get('faith') getFaith(@Req() req: any) { return this.profiles.getFaith(req.user.id); }
  @Put('faith') updateFaith(@Req() req: any, @Body() dto: UpdateFaithDto) { return this.profiles.updateFaith(req.user.id, dto); }
  @Get('preferences') getPreferences(@Req() req: any) { return this.profiles.getPreferences(req.user.id); }
  @Put('preferences') updatePreferences(@Req() req: any, @Body() dto: UpdatePreferencesDto) { return this.profiles.updatePreferences(req.user.id, dto); }
  @Get('settings') getSettings(@Req() req: any) { return this.profiles.getSettings(req.user.id); }
  @Put('settings') updateSettings(@Req() req: any, @Body() dto: UpdateSettingsDto) { return this.profiles.updateSettings(req.user.id, dto); }
  @Get('blocks') listBlocks(@Req() req: any) { return this.profiles.listBlocks(req.user.id); }
  @Post('blocks') createBlock(@Req() req: any, @Body() dto: CreateBlockDto) { return this.profiles.createBlock(req.user.id, dto.blockedUserId, dto.reason); }
  @Delete('blocks/:blockedUserId') removeBlock(@Req() req: any, @Param('blockedUserId', new ParseUUIDPipe()) blockedUserId: string) { return this.profiles.removeBlock(req.user.id, blockedUserId); }
}