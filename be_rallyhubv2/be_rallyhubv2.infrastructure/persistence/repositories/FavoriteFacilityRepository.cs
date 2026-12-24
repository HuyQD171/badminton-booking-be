using be_rallyhubv2.domain.entities;
using be_rallyhubv2.domain.enums;
using be_rallyhubv2.domain.repositories;
using Microsoft.EntityFrameworkCore;

namespace be_rallyhubv2.infrastructure.persistence.repositories;

public sealed class FavoriteFacilityRepository(AppDbContext dbContext)
    : RepositoryBase<FavoriteFacility>(dbContext), IFavoriteFacilityRepository
{
    public Task<FacilityStatus?> GetFacilityStatusAsync(Guid facilityId, CancellationToken cancellationToken)
        => DbContext.Facilities.AsNoTracking()
            .Where(facility => facility.Id == facilityId)
            // Ép sang enum nullable để khi không tìm thấy cơ sở, kết quả là null thay vì Draft (0).
            .Select(facility => (FacilityStatus?)facility.Status)
            .SingleOrDefaultAsync(cancellationToken);

    public Task<FavoriteFacility?> FindIncludingDeletedAsync(Guid userId, Guid facilityId, CancellationToken cancellationToken)
        => ByUserAndFacility(userId, facilityId).AsNoTracking().SingleOrDefaultAsync(cancellationToken);

    public Task<int> RestoreAsync(Guid userId, Guid facilityId, DateTimeOffset now, CancellationToken cancellationToken)
        => ByUserAndFacility(userId, facilityId)
            // Kiểm tra lại ngay khi ghi để hai request đồng thời không cùng khôi phục một lượt thích.
            .Where(favorite => favorite.IsDeleted)
            .ExecuteUpdateAsync(update => update
                .SetProperty(favorite => favorite.IsDeleted, false)
                // Danh sách sắp theo CreatedAt nên cơ sở vừa thích lại sẽ lên đầu.
                .SetProperty(favorite => favorite.CreatedAt, now)
                .SetProperty(favorite => favorite.UpdatedAt, now), cancellationToken);

    // IQueryable chỉ xây dựng truy vấn. BaseEntityConfiguration dùng HasQueryFilter
    // để EF Core tự thêm điều kiện IsDeleted == false khi truy vấn FavoriteFacility.
    // IgnoreQueryFilters bỏ qua bộ lọc đó để tìm và khôi phục lượt thích đã xóa mềm.
    // Điều kiện Where bên dưới vẫn giới hạn đúng người dùng và cơ sở.
    // Ví dụ Huy bỏ thích sân A. Dòng cũ vẫn còn trong database với IsDeleted = true.
    // Nếu bỏ IgnoreQueryFilters(), EF Core thêm điều kiện IsDeleted = false nên loại dòng đó.
    // Khi không còn dòng nào khớp, SingleOrDefaultAsync() trong FindIncludingDeletedAsync trả về null.
    // Có IgnoreQueryFilters(), handler tìm thấy dòng cũ v.
    private IQueryable<FavoriteFacility> ByUserAndFacility(Guid userId, Guid facilityId)
        => Set.IgnoreQueryFilters()
            .Where(favorite => favorite.UserId == userId && favorite.FacilityId == facilityId);

    // TÂM (Remove)
    public async Task<bool> SoftDeleteAsync(Guid userId, Guid facilityId, DateTimeOffset now, CancellationToken cancellationToken)
        //Set đã tự lọc IsDeleted = false (global filter) nên "lượt thích đang hiển thị" khỏi viết lại
        //Any(...) kiểm cơ sở chưa bị xóa: Facility cũng có global filter nên cơ sở đã xóa sẽ không tìm thấy
        //ExecuteUpdateAsync = 1 câu UPDATE chạy thẳng, không tải entity lên, trả về SỐ DÒNG bị ảnh hưởng
        => await Set
            .Where(x => x.UserId == userId
                        && x.FacilityId == facilityId
                        && DbContext.Set<Facility>().Any(f => f.Id == x.FacilityId))
            .ExecuteUpdateAsync(s => s
                .SetProperty(x => x.IsDeleted, true)
                .SetProperty(x => x.UpdatedAt, now), cancellationToken) == 1;

    // TÂM (List)
    public async Task<(IReadOnlyList<FavoriteFacilityItem> Items, int TotalCount)> GetPageAsync(Guid userId, int skip,
        int take,
        CancellationToken cancellationToken) //nhận vào ID để lấy đúng ID của ng đó và sô trang yêu cầu và số lượng của mỗi trang hiển thị
    {
        //Bước 1-3: nguồn + join + lọc theo user
        // => tạo bộ lọc dùng chung
        var query = from fav in Set.AsNoTracking()
                    join facility in DbContext.Set<Facility>()
                        on fav.FacilityId equals facility.Id
                    where fav.UserId == userId
                    select new { fav.CreatedAt, Facility = facility };
        //hiểu ở đây tại sao dùng select new: thì nếu học SQL khi ta join 2 bảng lại ta sẽ được 1 bảng có đầy đủ cột của cả 2 1 dòng sẽ rất là nhiều cột nhma đó là ở khai niệm bảng
        // Còn qua C# ta quy nó về là mỗi dòng là 1 đối tượng, mà ta đang cần 2 dối tượng nên ta sẽ có 1 dòng có 2 đối tượng dduwoj biểu diễn là
        //{
        //Favorite:{CreateAt}
        //Facility:{ID, name,....}
        //}
        // => LƯU Ý: nãy giờ chưa có chạy query chỉ ra ta đã vẽ ra các bước để query như 1 tấm bản đồ được vẽ lên giấy thôi và tờ giấy đó là query. Nó chỉ  SQL khi gặp CountAsync, ToListAsync

        //LƯU Ý cái nữa: ta đã có setup bộ lọc trạng thái IsDeleted ngay ở BaseEntityCf rồi

        //Lớp 2: đếm tổng
        var totalCount = await query.CountAsync(cancellationToken);

        //Lớp 3: Lấy một trang
        var items = await query
            .OrderByDescending(x => x.CreatedAt)
            .ThenBy(x => x.Facility.Id)//đk th2
            .Skip(skip)
            .Take(take)
            .Select(x => new FavoriteFacilityItem(//với mỗi dòng dựng nó thành kiểu Object đó - chỉ lấy các cột cần hoi
                x.Facility.Id,
                x.Facility.Name,
                x.Facility.AddressLine + ", " + x.Facility.District + ", " + x.Facility.Province,
                DbContext.Set<FacilityImage>()
                    .Where(i => i.FacilityId == x.Facility.Id && i.IsCover)
                    .OrderBy(i => i.DisplayOrder)
                    .Select(i => i.ImageUrl)
                    .FirstOrDefault(),
                x.Facility.Status == FacilityStatus.Active))//truy vấn con tìm ảnh bìa của mỗi cơ sở, k có thì null
            .ToListAsync(cancellationToken);

        //trả ra cặp giá trị
        return (items, totalCount);

    }
}
