using be_rallyhubv2.domain.entities;
using be_rallyhubv2.domain.enums;

namespace be_rallyhubv2.domain.repositories;

public sealed record FavoriteFacilityItem(Guid FacilityId, string Name, string Address, string? CoverImageUrl, bool IsActive);

public interface IFavoriteFacilityRepository
{
    void Add(FavoriteFacility entity);

    // Trả về null nếu cơ sở không tồn tại hoặc đã xóa.
    Task<FacilityStatus?> GetFacilityStatusAsync(Guid facilityId, CancellationToken cancellationToken);

    // Đọc cả lượt thích đã xóa để khôi phục đúng dòng cũ.
    Task<FavoriteFacility?> FindIncludingDeletedAsync(Guid userId, Guid facilityId, CancellationToken cancellationToken);

    // Chỉ cập nhật dòng đã xóa, đặt CreatedAt và UpdatedAt bằng now. Trả về số dòng cập nhật.
    Task<int> RestoreAsync(Guid userId, Guid facilityId, DateTimeOffset now, CancellationToken cancellationToken);

    // TÂM (Remove): UPDATE có điều kiện IsDeleted = false và Facility chưa xóa. true khi đúng 1 dòng bị ảnh hưởng.
    Task<bool> SoftDeleteAsync(Guid userId, Guid facilityId, DateTimeOffset now, CancellationToken cancellationToken);

    // TÂM (List): dòng chính chủ chưa xóa, join Facility chưa xóa, OrderBy CreatedAt DESC, FacilityId ASC.
    Task<(IReadOnlyList<FavoriteFacilityItem> Items, int TotalCount)> GetPageAsync(Guid userId, int skip, int take, CancellationToken cancellationToken);
}
