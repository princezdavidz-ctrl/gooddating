import { DiscoveryController } from './discovery.controller';

describe('DiscoveryController', () => {
  const service = { discover: jest.fn().mockResolvedValue({ items: [], pagination: {} }), swipe: jest.fn(), listMatches: jest.fn() };
  const controller = new DiscoveryController(service as any);
  it('scopes discovery to the authenticated account', async () => {
    await controller.discover({ user: { id: 'viewer-id' } }, { limit: 10, offset: 0 } as any);
    expect(service.discover).toHaveBeenCalledWith('viewer-id', 10, 0);
  });
  it('submits swipe actions for the authenticated account', async () => {
    const dto = { targetUserId: 'target-id', action: 'LIKE' } as any;
    await controller.swipe({ user: { id: 'viewer-id' } }, dto);
    expect(service.swipe).toHaveBeenCalledWith('viewer-id', 'target-id', 'LIKE');
  });
  it('lists only the authenticated account matches', async () => {
    await controller.matches({ user: { id: 'viewer-id' } });
    expect(service.listMatches).toHaveBeenCalledWith('viewer-id');
  });
});