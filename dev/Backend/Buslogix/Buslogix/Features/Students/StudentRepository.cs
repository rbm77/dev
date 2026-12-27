using System.Data;
using MySqlConnector;
using static Buslogix.Common.Shared.Enums;

namespace Buslogix.Features.Students
{
    public class StudentRepository(IDataAccess dataAccess) : IStudentRepository
    {

        public async Task<Student?> GetStudent(int companyId, int id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            List<Student> rows = await dataAccess.ExecuteReader("get_student", CommandType.StoredProcedure,
                static reader => new Student
                {
                    Id = reader.GetInt32OrDefault(0),
                    Name = reader.GetStringOrDefault(1),
                    LastName = reader.GetStringOrDefault(2),
                    Address = reader.GetStringOrDefault(3),
                    IdentityDocument = reader.GetStringOrDefault(4),
                    RouteId = reader.GetInt32OrDefault(5),
                    GradeId = reader.GetInt32OrDefault(6),
                    IsActive = reader.GetBooleanOrDefault(7)
                }, parameters);

            return rows.Count > 0 ? rows[0] : null;
        }

        public async Task<List<Student>> GetStudentsByIds(int companyId, string idsJson)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_ids_json"] = idsJson
            };

            return await dataAccess.ExecuteReader("get_students_by_ids", CommandType.StoredProcedure,
                static reader => new Student
                {
                    Id = reader.GetInt32OrDefault(0),
                    Name = reader.GetStringOrDefault(1),
                    LastName = reader.GetStringOrDefault(2),
                    Address = reader.GetStringOrDefault(3),
                    IdentityDocument = reader.GetStringOrDefault(4),
                    RouteId = reader.GetInt32OrDefault(5),
                    GradeId = reader.GetInt32OrDefault(6),
                    IsActive = reader.GetBooleanOrDefault(7)
                }, parameters);
        }

        public async Task<PagedResult<Student>> GetStudents(
            int companyId,
            bool? isActive,
            string? identityDocument,
            string? search,
            PersonSearchField? searchBy,
            int? routeId,
            int? gradeId,
            int page,
            int pageSize
        )
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_is_active"] = isActive,
                ["p_identity_document"] = identityDocument,
                ["p_search"] = search,
                ["p_search_by"] = (int?)searchBy,
                ["p_route_id"] = routeId,
                ["p_grade_id"] = gradeId,
                ["p_page"] = page,
                ["p_page_size"] = pageSize
            };

            (List<Student> items, long totalCount) = await dataAccess.ExecuteReaderPaged("get_students", CommandType.StoredProcedure,
                static reader => new Student
                {
                    Id = reader.GetInt32OrDefault(0),
                    Name = reader.GetStringOrDefault(1),
                    LastName = reader.GetStringOrDefault(2),
                    IdentityDocument = reader.GetStringOrDefault(3),
                    RouteId = reader.GetInt32OrDefault(4),
                    GradeId = reader.GetInt32OrDefault(5),
                    IsActive = reader.GetBooleanOrDefault(6)
                }, parameters);

            return new PagedResult<Student>
            {
                Items = items,
                TotalCount = totalCount,
                Page = page,
                PageSize = pageSize
            };
        }

        public async Task<int> InsertStudent(int companyId, Student student)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_name"] = student.Name,
                ["p_lastname"] = student.LastName,
                ["p_address"] = student.Address,
                ["p_identity_document"] = NullIfBlank(student.IdentityDocument),
                ["p_route_id"] = student.RouteId,
                ["p_grade_id"] = student.GradeId,
                ["p_is_active"] = student.IsActive
            };

            try
            {
                object? result = await dataAccess.ExecuteScalar("insert_student", CommandType.StoredProcedure, parameters);
                return result != null ? (int)result : 0;
            }
            catch (MySqlException ex) when (IdentityDocumentInUseException.IsCauseOf(ex))
            {
                throw new IdentityDocumentInUseException(ex);
            }
        }

        public async Task<int> UpdateStudent(int companyId, int id, Student student)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id,
                ["p_name"] = student.Name,
                ["p_lastname"] = student.LastName,
                ["p_address"] = student.Address,
                ["p_identity_document"] = NullIfBlank(student.IdentityDocument),
                ["p_route_id"] = student.RouteId,
                ["p_grade_id"] = student.GradeId,
                ["p_is_active"] = student.IsActive
            };

            try
            {
                return await dataAccess.ExecuteNonQuery("update_student", CommandType.StoredProcedure, parameters);
            }
            catch (MySqlException ex) when (IdentityDocumentInUseException.IsCauseOf(ex))
            {
                throw new IdentityDocumentInUseException(ex);
            }
        }

        public async Task<int> DeleteStudent(int companyId, int id)
        {
            Dictionary<string, object?> parameters = new()
            {
                ["p_company_id"] = companyId,
                ["p_id"] = id
            };

            return await dataAccess.ExecuteNonQuery("delete_student", CommandType.StoredProcedure, parameters);
        }

        /// <summary>The document is optional: a blank one is stored as NULL, so students without a document never collide in the unique key.</summary>
        private static string? NullIfBlank(string? value)
        {
            return string.IsNullOrWhiteSpace(value) ? null : value;
        }
    }
}