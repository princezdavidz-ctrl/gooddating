import { Body, Controller, Delete, Get, Patch, Param, Post, Query, Req, UseGuards } from '@nestjs/common';
import { AccessTokenGuard } from '../auth/access-token.guard';
import { NotificationsService } from './notifications.service';
import { PushTokenDto } from './push-token.dto';

@Controller('notifications')
@UseGuards(AccessTokenGuard)
export class NotificationsController {
  constructor(private readonly notifications: NotificationsService) {}

  @Post('device-tokens')
  registerPushToken(@Req() req: any, @Body() body: PushTokenDto) {
    return this.notifications.registerPushToken(req.user.id, body.token);
  }

  @Delete('device-tokens')
  unregisterPushToken(@Req() req: any, @Body() body: PushTokenDto) {
    return this.notifications.unregisterPushToken(req.user.id, body.token);
  }

  @Get()
  list(@Req() req: any, @Query('limit') limit?: string) {
    return this.notifications.list(req.user.id, Number(limit ?? 30));
  }

  @Patch('read-all')
  markAllRead(@Req() req: any) {
    return this.notifications.markAllRead(req.user.id);
  }

  @Patch(':notificationId/read')
  markRead(@Req() req: any, @Param('notificationId') notificationId: string) {
    return this.notifications.markRead(req.user.id, notificationId);
  }
}
