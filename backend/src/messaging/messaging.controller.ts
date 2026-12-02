import { Body, Controller, Get, Param, ParseIntPipe, ParseUUIDPipe, Patch, Post, Query, Req, UseGuards } from '@nestjs/common';
import { AccessTokenGuard } from '../auth/access-token.guard';
import { MessagingService } from './messaging.service';
import { SendMessageDto } from './dto/send-message.dto';

@Controller()
@UseGuards(AccessTokenGuard)
export class MessagingController {
  constructor(private readonly messaging: MessagingService) {}

  @Get('conversations')
  list(@Req() req: any) {
    return this.messaging.listConversations(req.user.id);
  }

  @Post('conversations/from-match/:matchId')
  open(@Req() req: any, @Param('matchId', new ParseUUIDPipe()) matchId: string) {
    return this.messaging.openConversation(req.user.id, matchId);
  }

  @Get('conversations/:conversationId/messages')
  messages(
    @Req() req: any,
    @Param('conversationId', new ParseUUIDPipe()) conversationId: string,
    @Query('limit', new ParseIntPipe({ optional: true })) limit = 50,
    @Query('before') before?: string,
  ) {
    const bounded = Math.min(Math.max(limit, 1), 100);
    return this.messaging.getMessages(req.user.id, conversationId, bounded, before);
  }

  @Post('conversations/:conversationId/messages')
  send(@Req() req: any, @Param('conversationId', new ParseUUIDPipe()) conversationId: string, @Body() dto: SendMessageDto) {
    return this.messaging.sendMessage(req.user.id, conversationId, dto.body);
  }

  @Patch('conversations/:conversationId/read')
  read(@Req() req: any, @Param('conversationId') conversationId: string) {
    return this.messaging.markRead(req.user.id, conversationId);
  }
}
