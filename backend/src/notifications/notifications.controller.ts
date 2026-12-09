import { Controller, Get, Patch, Param, Query, Req, UseGuards } from '@nestjs/common';
import { AccessTokenGuard } from '../auth/access-token.guard';
import { NotificationsService } from './notifications.service';

@Controller('notifications')
@UseGuards(AccessTokenGuard)
export class NotificationsController {
  constructor(private readonly notifications: NotificationsService) {}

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
