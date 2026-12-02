import { ProfilesController } from './profiles.controller';

describe('ProfilesController', () => {
  const service = {
    getMe: jest.fn().mockResolvedValue({ id: 'user-1' }),
    updateProfile: jest.fn().mockResolvedValue({ fullName: 'Test User' }),
    getFaith: jest.fn().mockResolvedValue({ denomination: 'Anglican' }),
    updateFaith: jest.fn(),
    getPreferences: jest.fn(),
    updatePreferences: jest.fn(),
    getSettings: jest.fn(),
    updateSettings: jest.fn(),
    listBlocks: jest.fn(),
    createBlock: jest.fn(),
    removeBlock: jest.fn(),
  };
  const controller = new ProfilesController(service as any);
  it('uses the authenticated account for profile reads', async () => {
    await expect(controller.getMe({ user: { id: 'user-1' } })).resolves.toEqual({ id: 'user-1' });
    expect(service.getMe).toHaveBeenCalledWith('user-1');
  });
  it('uses the authenticated account for profile updates', async () => {
    const dto = { fullName: 'Test User' } as any;
    await controller.updateProfile({ user: { id: 'user-1' } }, dto);
    expect(service.updateProfile).toHaveBeenCalledWith('user-1', dto);
  });
  it('routes faith updates through the authenticated account', async () => {
    const dto = { denomination: 'Anglican' } as any;
    await controller.updateFaith({ user: { id: 'user-1' } }, dto);
    expect(service.updateFaith).toHaveBeenCalledWith('user-1', dto);
  });
});