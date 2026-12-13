package com.smartcampus.backend.common.validation;

import jakarta.validation.Constraint;
import jakarta.validation.ConstraintValidator;
import jakarta.validation.ConstraintValidatorContext;
import jakarta.validation.Payload;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;
import java.lang.annotation.ElementType;
import java.nio.charset.StandardCharsets;

/** MySQL TEXT is limited by encoded byte length. */
@Target({ElementType.FIELD, ElementType.PARAMETER, ElementType.RECORD_COMPONENT})
@Retention(RetentionPolicy.RUNTIME)
@Constraint(validatedBy = TextColumn.Validator.class)
public @interface TextColumn {
    String message() default "Text exceeds 65535 UTF-8 bytes";
    Class<?>[] groups() default {};
    Class<? extends Payload>[] payload() default {};

    class Validator implements ConstraintValidator<TextColumn, String> {
        @Override
        public boolean isValid(String text, ConstraintValidatorContext context) {
            return text == null || (text.length() <= 65535 && text.getBytes(StandardCharsets.UTF_8).length <= 65535);
        }
    }
}
